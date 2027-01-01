#!@BASH@
# Test observation shim, not real Java. Logs NUL-separated argv, role, jar
# path, profile environment, GTK theme environment, JVM property and actual
# JAR content hash.
set -u

log_dir="${JAVA_SHIM_LOG_DIR:-}"
args=("$@")
role=unknown
jar_path=""
for ((i = 0; i < ${#args[@]}; i++)); do
  if [ "${args[$i]}" = "-jar" ]; then
    jar_path="${args[$((i + 1))]:-}"
    case "$jar_path" in
      */autofirmaConfigurador.jar) role=configurator ;;
      */autofirma.jar) role=app ;;
    esac
    break
  fi
done

jvm_property=""
for arg in "${args[@]}"; do
  case "$arg" in
    -Des.gob.afirma.keystores.mozilla.UseEnvironmentVariables=*)
      jvm_property="$arg"
      ;;
  esac
done

fd8=closed
fd9=closed
if [ -e "/proc/$$/fd/8" ]; then fd8=open; fi
if [ -e "/proc/$$/fd/9" ]; then fd9=open; fi

if [ -n "$log_dir" ]; then
  {
    printf '%s\0' "${args[@]}"
  } > "$log_dir/${role}.argv"
  printf '%s\0' "$jar_path" > "$log_dir/${role}.jarpath"
  printf '%s\n' "${#args[@]}" > "$log_dir/${role}.argc"
  printf '%s\n' "$role" > "$log_dir/${role}.role"
  printf '%s\n' "$jvm_property" > "$log_dir/${role}.property"
  printf 'fd8=%s fd9=%s\n' "$fd8" "$fd9" > "$log_dir/${role}.fds"
  if [ "${AFIRMA_NSS_PROFILES_INI+x}" = "x" ]; then
    {
      printf 'SET\0'
      printf '%s\0' "$AFIRMA_NSS_PROFILES_INI"
    } > "$log_dir/${role}.profile_env"
  else
    printf 'UNSET\0' > "$log_dir/${role}.profile_env"
  fi
  if [ "${GTK_THEME+x}" = "x" ]; then
    {
      printf 'SET\0'
      printf '%s\0' "$GTK_THEME"
    } > "$log_dir/${role}.gtk_theme"
  else
    printf 'UNSET\0' > "$log_dir/${role}.gtk_theme"
  fi
  if [ -n "$jar_path" ] && [ -r "$jar_path" ]; then
    sha256sum -- "$jar_path" 2>/dev/null | cut -d' ' -f1 > "$log_dir/${role}.jar_hash_before"
  else
    printf 'unreadable\n' > "$log_dir/${role}.jar_hash_before"
  fi
fi

barrier_dir="${JAVA_SHIM_BARRIER_DIR:-}"
barrier_id="${JAVA_SHIM_ID:-}"
if [ -n "$barrier_dir" ] && [ -n "$barrier_id" ]; then
  mkdir -p -- "$barrier_dir"
  printf '%s\n' "$$" > "$barrier_dir/$barrier_id.started"
  deadline=$((SECONDS + ${JAVA_SHIM_BARRIER_TIMEOUT:-25}))
  while [ ! -e "$barrier_dir/$barrier_id.release" ]; do
    if [ "$SECONDS" -ge "$deadline" ]; then
      echo "[-] java shim barrier timeout" >&2
      exit 124
    fi
    sleep 0.05
  done
fi

if [ -n "${JAVA_SHIM_SLEEP:-}" ]; then
  sleep "$JAVA_SHIM_SLEEP"
fi

if [ "$role" = "app" ] || [ "$role" = "configurator" ]; then
  if [ -n "$jar_path" ] && { [ ! -f "$jar_path" ] || [ ! -r "$jar_path" ]; }; then
    echo "Error: Unable to access jarfile $jar_path" >&2
    exit 1
  fi
fi

if [ -n "$log_dir" ] && [ "$role" = "app" ] && [ -n "$jar_path" ]; then
  if [ -r "$jar_path" ]; then
    # Open the JAR after delays/barriers to record the bytes actually visible.
    if exec 3< "$jar_path"; then
      sha256sum -- /proc/$$/fd/3 2>/dev/null | cut -d' ' -f1 > "$log_dir/${role}.jar_hash_after"
      exec 3<&-
    else
      printf 'unreadable\n' > "$log_dir/${role}.jar_hash_after"
    fi
  else
    printf 'unreadable\n' > "$log_dir/${role}.jar_hash_after"
  fi
fi

status="${JAVA_SHIM_STATUS:-0}"
case "$role" in
  configurator)
    if [ -n "${JAVA_SHIM_CONFIGURATOR_STATUS:-}" ]; then status="$JAVA_SHIM_CONFIGURATOR_STATUS"; fi
    ;;
  app)
    if [ -n "${JAVA_SHIM_APP_STATUS:-}" ]; then status="$JAVA_SHIM_APP_STATUS"; fi
    ;;
esac
exit "$status"
