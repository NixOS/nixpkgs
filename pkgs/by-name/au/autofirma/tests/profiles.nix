{
  runCommand,
  autofirmaJars,
  python3,
  jdk17,
  coreutils,
}:

runCommand "autofirma-profiles-test"
  {
    nativeBuildInputs = [
      python3
      jdk17
      coreutils
    ];
  }
  ''
    set -euo pipefail
    work="$(mktemp -d)"
    python3 ${./fixtures/profiles.py} \
      --work "$work" \
      --fixtures ${./fixtures} \
      --java ${jdk17}/bin/java \
      --javac ${jdk17}/bin/javac \
      --jars ${autofirmaJars} \
      --coreutils ${coreutils}/bin
    mkdir -p $out
    echo "autofirma profile checks passed" > $out/result
  ''
