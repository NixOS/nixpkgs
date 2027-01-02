{
  runCommand,
  shellcheck,
  autofirmaRun,
  autofirmaSetupRun,
}:

runCommand "autofirma-shellcheck-test"
  {
    nativeBuildInputs = [ shellcheck ];
  }
  ''
    set -euo pipefail

    version="$(shellcheck --version | sed -n 's/^version: //p')"
    echo "[i] shellcheck version: $version"
    if [ -n "$version" ]; then
      echo "[PASS] shellcheck version reported: $version"
    else
      echo "[FAIL] shellcheck version could not be determined"
      exit 1
    fi

    if shellcheck --shell=bash ${autofirmaRun} ${autofirmaSetupRun}; then
      echo "[PASS] T06 shellcheck clean for autofirmaRun and autofirmaSetupRun"
    else
      echo "[FAIL] T06 shellcheck reported diagnostics"
      exit 1
    fi

    mkdir -p $out
    echo "autofirma shellcheck checks passed" > $out/result
  ''
