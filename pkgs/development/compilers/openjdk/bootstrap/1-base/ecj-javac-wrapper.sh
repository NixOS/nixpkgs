#!@shell@
# javac-compatible frontend for ECJ running on JamVM (port of ecj-javac-wrapper).
set -eu

export CLASSPATH="@ecjJar@${CLASSPATH:+:$CLASSPATH}"

vm_args=()
ecj_args=()
has_bootcp="" has_source="" has_target="" has_cp=""

for arg in "$@"; do
  case "$arg" in
  -J*)
    vm_args+=("${arg#-J}")
    continue
    ;;
  -bootclasspath) has_bootcp=1 ;;
  -source) has_source=1 ;;
  -target) has_target=1 ;;
  -cp | -classpath) has_cp=1 ;;
  esac
  ecj_args+=("$arg")
done

if [ "$#" -eq 0 ]; then
  echo "javac: no arguments given!" >&2
  exit 1
fi

# ECJ rejets duplicate -bootclasspath/-source/-target, so only add missing ones.
[ -n "$has_cp" ] || ecj_args=(-cp . "${ecj_args[@]}")
[ -n "$has_target" ] || ecj_args=(-target 1.5 "${ecj_args[@]}")
[ -n "$has_source" ] || ecj_args=(-source 1.5 "${ecj_args[@]}")
[ -n "$has_bootcp" ] || ecj_args=(-bootclasspath "@bootclasspath@" "${ecj_args[@]}")

exec @jamvm@ "${vm_args[@]}" org.eclipse.jdt.internal.compiler.batch.Main -nowarn "${ecj_args[@]}"
