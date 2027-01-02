{
  runCommand,
  autofirmaJars,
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

runCommand "autofirma-trust-test"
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
    python3 ${./fixtures/trust.py} \
      --work "$work" \
      --fixtures ${./fixtures} \
      --bash ${bash}/bin/bash \
      --coreutils ${coreutils}/bin \
      --diffutils ${diffutils}/bin \
      --findutils ${findutils}/bin \
      --util-linux ${util-linux}/bin \
      --wrapper-setup ${autofirmaSetupRun} \
      --jars ${autofirmaJars} \
      --version ${version} \
      --openssl ${openssl}/bin/openssl \
      --old-certutil ${nss.tools}/bin/certutil \
      --new-certutil ${nss_latest.tools}/bin/certutil \
      --pty-helper ${./fixtures/pty-run.py}
    mkdir -p $out
    echo "autofirma trust checks passed" > $out/result
  ''
