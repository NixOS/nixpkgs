#!@BASH@
# Test observation wrapper around the real NSS certutil. It records only
# invocation metadata (identity, arguments and password-file mode), never
# password-file contents, then execs the real certutil. Optional bounded fault
# injection can fail a targeted -A (legacy) or a targeted NEW -L inspection
# (-n SocketAutoFirma -r on an exact SQL store) before exec. Optional hooks
# simulate legacy trust visibility and legacy authentication failures without
# depending on the pinned NSS versions.
set -u

real_certutil="@REAL@"
observe_id="@ID@"
log_dir="${CERTUTIL_OBSERVE_LOG_DIR:?CERTUTIL_OBSERVE_LOG_DIR is required}"
mkdir -p -- "$log_dir"

op=""
passfile=""
db_arg=""
nick_arg=""
export_requested=0
i=1
while [ "$i" -le "$#" ]; do
  arg="${!i}"
  case "$arg" in
    -L|-A|-D|-K|-N|-G|-S|-M)
      op="$arg"
      ;;
    -f)
      value_index=$((i + 1))
      passfile="${!value_index:-}"
      ;;
    -d)
      value_index=$((i + 1))
      db_arg="${!value_index:-}"
      ;;
    -n)
      value_index=$((i + 1))
      nick_arg="${!value_index:-}"
      ;;
    -r)
      export_requested=1
      ;;
  esac
  i=$((i + 1))
done

mode="none"
if [ -n "$passfile" ] && [ -e "$passfile" ]; then
  mode="$(stat -Lc '%a' -- "$passfile" 2>/dev/null || printf 'unknown')"
fi

{
  printf 'I\0%s\0%s\0%s\0%s\0' "$observe_id" "$op" "$#" "$passfile"
  for arg in "$@"; do
    printf '%s\0' "$arg"
  done
  printf 'M\0%s\0' "$mode"
} >> "$log_dir/observe.records"

if [ -n "${CERTUTIL_OBSERVE_FAIL_A_SUBSTR:-}" ] && [ "$op" = "-A" ]; then
  case "$db_arg" in
    *"$CERTUTIL_OBSERVE_FAIL_A_SUBSTR"*)
      printf '%s\0%s\0%s\0' "$observe_id" "$op" "$db_arg" >> "$log_dir/observe.failures"
      echo "[-] certutil-observe injected -A failure for $db_arg" >&2
      exit 255
      ;;
  esac
fi

if [ -n "${CERTUTIL_OBSERVE_FAIL_INSPECT_NEW_DB:-}" ] \
   && [ "$observe_id" = "new" ] && [ "$op" = "-L" ] && [ "$export_requested" -eq 1 ] \
   && [ "$nick_arg" = "SocketAutoFirma" ] \
   && [ "$db_arg" = "sql:$CERTUTIL_OBSERVE_FAIL_INSPECT_NEW_DB" ]; then
  printf '%s\0%s\0%s\0' "$observe_id" "$op" "$db_arg" >> "$log_dir/observe.failures"
  echo "[-] certutil-observe injected -L inspection failure for $db_arg" >&2
  exit 255
fi

log_simulated() {
  printf '%s\0%s\0%s\0%s\0' "$1" "$observe_id" "$op" "$db_arg" >> "$log_dir/observe.simulated"
  return 0
}

if [ -n "${CERTUTIL_OBSERVE_OLD_HIDE_TRUST_DB:-}" ] \
   && [ "$observe_id" = "old" ] && [ "$op" = "-L" ] \
   && [ -z "$nick_arg" ] && [ "$export_requested" -eq 0 ] \
   && [ "$db_arg" = "sql:$CERTUTIL_OBSERVE_OLD_HIDE_TRUST_DB" ]; then
  log_simulated hide-trust
  output="$("$real_certutil" "$@")"
  rc=$?
  while IFS= read -r line; do
    if [[ "$line" =~ ^(SocketAutoFirma[[:space:]]+).* ]]; then
      printf '%s,,\n' "${BASH_REMATCH[1]}"
    else
      printf '%s\n' "$line"
    fi
  done <<< "$output"
  exit "$rc"
fi

if [ -n "${CERTUTIL_OBSERVE_OLD_REJECT_AUTH_DB:-}" ] \
   && [ "$observe_id" = "old" ] && [ "$op" = "-K" ] \
   && [ "$db_arg" = "sql:$CERTUTIL_OBSERVE_OLD_REJECT_AUTH_DB" ]; then
  log_simulated reject-auth
  echo "SEC_ERROR_BAD_PASSWORD" >&2
  exit 255
fi

exec "$real_certutil" "$@"
