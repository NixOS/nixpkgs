{
  runCommand,
  autofirmaJars,
  autofirmaRun,
  autofirmaSetupRun,
  version,
  python3,
  bash,
  coreutils,
  diffutils,
  findutils,
  util-linux,
  openssl,
  nss,
  nss_latest,
}:

let
  fixtureStore =
    tag:
    runCommand "autofirma-fixture-store-${tag}" { } ''
      mkdir -p $out/lib/Autofirma
      printf 'fixture-${tag}-autofirma-jar\n' > $out/lib/Autofirma/autofirma.jar
      printf 'fixture-${tag}-configurator-jar\n' > $out/lib/Autofirma/autofirmaConfigurador.jar
      printf 'fixture-${tag}-png\n' > $out/lib/Autofirma/Autofirma.png
      (cd $out/lib/Autofirma && sha256sum autofirma.jar autofirmaConfigurador.jar Autofirma.png > payload.sha256)
    '';
  fixtureA = fixtureStore "a";
  fixtureB = fixtureStore "b";
in
runCommand "autofirma-wrapper-contracts-test"
  {
    nativeBuildInputs = [
      python3
      bash
      coreutils
      diffutils
      findutils
      util-linux
      openssl
      nss.tools
      nss_latest.tools
    ];
  }
  ''
    set -euo pipefail
    work="$(mktemp -d)"
    python3 ${./fixtures/wrapper_contracts.py} \
      --work "$work" \
      --fixtures ${./fixtures} \
      --bash ${bash}/bin/bash \
      --coreutils ${coreutils}/bin \
      --diffutils ${diffutils}/bin \
      --findutils ${findutils}/bin \
      --util-linux ${util-linux}/bin \
      --wrapper-app ${autofirmaRun} \
      --wrapper-setup ${autofirmaSetupRun} \
      --jars ${autofirmaJars} \
      --version ${version} \
      --openssl ${openssl}/bin/openssl \
      --old-certutil ${nss.tools}/bin/certutil \
      --new-certutil ${nss_latest.tools}/bin/certutil \
      --fixture-store-a ${fixtureA} \
      --fixture-store-b ${fixtureB} \
      --pty-helper ${./fixtures/pty-run.py}
    mkdir -p $out
    echo "autofirma wrapper contract checks passed" > $out/result
  ''
