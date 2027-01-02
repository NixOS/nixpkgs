#!@BASH@
# Test observation shim, not real certutil/NSS. Logs metadata only (argv
# fields and password-file mode, never password content) and keeps synthetic
# per-store state for wrapper contract tests.
set -u

shim_id="$(basename "$0")"
state_root="${CERTUTIL_SHIM_STATE:?CERTUTIL_SHIM_STATE is required}"
log_dir="${CERTUTIL_SHIM_LOG:?CERTUTIL_SHIM_LOG is required}"
mkdir -p -- "$state_root" "$log_dir" 2>/dev/null || true

op=""
db_arg=""
passfile="/dev/null"
nick=""
trust=""
import_file=""
export_requested=0
while [ $# -gt 0 ]; do
  arg="$1"
  shift
  case "$arg" in
    -L|-A|-D|-K|-N|-G|-S)
      op="$arg"
      ;;
    -d)
      db_arg="${1:-}"
      shift || true
      ;;
    -f)
      passfile="${1:-/dev/null}"
      shift || true
      ;;
    -n)
      nick="${1:-}"
      shift || true
      ;;
    -t)
      trust="${1:-}"
      shift || true
      ;;
    -i)
      import_file="${1:-}"
      shift || true
      ;;
    -r)
      export_requested=1
      ;;
    *)
      ;;
  esac
done

case "$db_arg" in
  sql:*) db_dir="${db_arg#sql:}" ;;
  dbm:*) db_dir="${db_arg#dbm:}" ;;
  *) db_dir="$db_arg" ;;
esac
op_key="${op#-}"

pass_mode="none"
if [ -n "$passfile" ] && [ -e "$passfile" ]; then
  pass_mode="$(stat -Lc '%a' -- "$passfile" 2>/dev/null || printf 'unknown')"
fi
import_hash=""
if [ -n "$import_file" ] && [ -f "$import_file" ] && [ -r "$import_file" ]; then
  import_hash="$(sha256sum -- "$import_file" 2>/dev/null | cut -d' ' -f1)"
fi

{
  printf '%s\0' "$shim_id" "$op_key" "$db_dir" "$passfile" "$nick" "$trust" \
    "$import_hash" "$import_file" "$pass_mode"
} >> "$log_dir/certutil.records"
if [ "${GTK_THEME+x}" = "x" ]; then
  printf 'SET\0%s\0' "$GTK_THEME" >> "$log_dir/certutil.gtk_theme"
else
  printf 'UNSET\0' >> "$log_dir/certutil.gtk_theme"
fi

barrier_dir="${CERTUTIL_BARRIER_DIR:-}"
barrier_id="${CERTUTIL_BARRIER_ID:-}"
if [ -n "$barrier_dir" ] && [ -n "$barrier_id" ]; then
  mkdir -p -- "$barrier_dir"
  printf '%s\n' "$$" > "$barrier_dir/$barrier_id.started"
  deadline=$((SECONDS + ${CERTUTIL_BARRIER_TIMEOUT:-25}))
  while [ ! -e "$barrier_dir/$barrier_id.release" ]; do
    if [ "$SECONDS" -ge "$deadline" ]; then
      echo "[-] certutil shim barrier timeout" >&2
      exit 124
    fi
    sleep 0.05
  done
fi

if [ -n "${CERTUTIL_FAIL_DB_SUBSTR:-}" ]; then
  case "$db_dir" in
    *"$CERTUTIL_FAIL_DB_SUBSTR"*)
      if [ -z "${CERTUTIL_FAIL_OP:-}" ] || [ "$op_key" = "$CERTUTIL_FAIL_OP" ]; then
        printf '%s\0' "$shim_id" "$op_key" "$db_dir" >> "$log_dir/certutil.failures"
        echo "[-] certutil-shim injected failure for $db_dir" >&2
        exit 255
      fi
      ;;
  esac
fi

status_var="CERTUTIL_STATUS_${op_key:-ANY}"
if [ -n "${!status_var:-}" ]; then
  exit "${!status_var}"
fi

if [ "$op_key" = "K" ] && [ -n "${CERTUTIL_REQUIRE_PASSWORD:-}" ]; then
  expected="${CERTUTIL_EXPECTED_PASSWORD:-}"
  supplied_ok=0
  if [ "$passfile" != "/dev/null" ] && [ -f "$passfile" ] && [ -r "$passfile" ] && [ -s "$passfile" ]; then
    IFS= read -r supplied < "$passfile" || true
    if [ "${supplied:-}" = "$expected" ]; then
      supplied_ok=1
    fi
  fi
  if [ "$supplied_ok" -ne 1 ]; then
    echo "SEC_ERROR_BAD_PASSWORD: Incorrect password/PIN entered." >&2
    exit 255
  fi
fi

store_state="$state_root/$(printf '%s' "$db_dir" | sha256sum | cut -d' ' -f1)"
mkdir -p -- "$store_state" 2>/dev/null || true

nickname_state_key() {
  printf '%s' "$1" | sha256sum | cut -d' ' -f1
}

if [ "$op_key" = "K" ]; then
  echo "no keys found"
  exit 0
fi

if [ "$op_key" = "L" ]; then
  if [ -n "$nick" ] && [ "$export_requested" -eq 1 ]; then
    key="$(nickname_state_key "$nick")"
    if [ -f "$store_state/$key.der" ]; then
      cat -- "$store_state/$key.der"
      exit 0
    fi
    exit 255
  fi
  printf 'Certificate Nickname                                         Trust Attributes\n'
  printf '                                                             SSL,S/MIME,JAR/XPI\n'
  for nick_file in "$store_state"/*.nick; do
    [ -e "$nick_file" ] || continue
    key="${nick_file%.nick}"
    cert_nick="$(cat -- "$nick_file" 2>/dev/null || true)"
    cert_trust="$(cat -- "$key.trust" 2>/dev/null || true)"
    printf '%-60s %s\n' "$cert_nick" "$cert_trust"
  done
  exit 0
fi

if [ "$op_key" = "A" ]; then
  if [ -z "$import_file" ] || [ ! -f "$import_file" ] || [ ! -r "$import_file" ] || [ -z "$import_hash" ]; then
    echo "[-] certutil-shim unreadable import input" >&2
    exit 255
  fi
  key="$(nickname_state_key "$nick")"
  cp -- "$import_file" "$store_state/$key.der"
  printf '%s' "$nick" > "$store_state/$key.nick"
  printf '%s' "$trust" > "$store_state/$key.trust"
  exit 0
fi

if [ "$op_key" = "D" ]; then
  key="$(nickname_state_key "$nick")"
  rm -f -- "$store_state/$key.der" "$store_state/$key.nick" "$store_state/$key.trust"
  exit 0
fi

exit 0
