{
  runCommand,
  lib,
  autofirma,
  coreutils,
  gnugrep,
}:

let
  meta = autofirma.meta;
  check = name: condition: ''
    if ${if condition then "true" else "false"}; then
      echo "[PASS] ${name}"
    else
      echo "[FAIL] ${name}"
      exit 1
    fi
  '';
in
runCommand "autofirma-installed-test"
  {
    nativeBuildInputs = [
      coreutils
      gnugrep
    ];
  }
  ''
    set -euo pipefail

    for entry in autofirma autofirma-setup; do
      if [ -x "${autofirma}/bin/$entry" ]; then
        echo "[PASS] T01 executable bin/$entry"
      else
        echo "[FAIL] T01 bin/$entry is not executable"
        exit 1
      fi
    done

    desktop="${autofirma}/share/applications/autofirma.desktop"
    if [ -f "$desktop" ]; then
      echo "[PASS] T01 desktop entry present"
    else
      echo "[FAIL] T01 desktop entry missing"
      exit 1
    fi

    check_field() {
      local field="$1"
      local expected="$2"
      local label="$3"
      if grep -Fxq "$field=$expected" "$desktop"; then
        echo "[PASS] $label"
      else
        echo "[FAIL] $label (expected $field=$expected)"
        exit 1
      fi
    }

    check_field Type Application "T01 Type=Application"
    check_field Version 1.5 "T01 Version=1.5"
    check_field Categories Office "T01 Categories=Office"
    check_field MimeType x-scheme-handler/afirma "T01 MimeType=x-scheme-handler/afirma"
    check_field StartupWMClass autofirma "T01 StartupWMClass=autofirma"
    check_field 'Name[es_ES]' AutoFirma "T01 Name[es_ES]=AutoFirma"

    if grep -q '^Encoding=' "$desktop"; then
      echo "[FAIL] T01 desktop contains Encoding="
      exit 1
    else
      echo "[PASS] T01 no Encoding= field"
    fi

    if [ "$(grep -c '^Exec=' "$desktop")" -eq 1 ]; then
      echo "[PASS] T01 single Exec field"
    else
      echo "[FAIL] T01 expected exactly one Exec field"
      exit 1
    fi

    exec_line="$(sed -n 's/^Exec=//p' "$desktop")"
    if [ "$(printf '%s' "$exec_line" | grep -o '%u' | wc -l)" -eq 1 ] \
        && printf '%s' "$exec_line" | grep -Eq ' %u$'; then
      echo "[PASS] T01 Exec contains single %u field"
    else
      echo "[FAIL] T01 Exec must contain exactly one trailing %u field: $exec_line"
      exit 1
    fi

    exec_target="''${exec_line% %u}"
    if [ -x "$exec_target" ]; then
      echo "[PASS] T01 Exec target exists and is executable"
    else
      echo "[FAIL] T01 Exec target missing or not executable: $exec_target"
      exit 1
    fi

    if [ "$(grep -c '^Icon=' "$desktop")" -eq 1 ]; then
      echo "[PASS] T01 single Icon field"
    else
      echo "[FAIL] T01 expected exactly one Icon field"
      exit 1
    fi

    icon_line="$(sed -n 's/^Icon=//p' "$desktop")"
    case "$icon_line" in
      *-autofirma-jars-*/lib/Autofirma/Autofirma.png)
        echo "[PASS] T02 Icon points at autofirmaJars/lib/Autofirma/Autofirma.png"
        ;;
      *)
        echo "[FAIL] T02 unexpected Icon path: $icon_line"
        exit 1
        ;;
    esac

    if [ -r "$icon_line" ] && [ -s "$icon_line" ]; then
      echo "[PASS] T02 desktop Icon target readable and non-empty"
    else
      echo "[FAIL] T02 desktop Icon target missing, unreadable or empty: $icon_line"
      exit 1
    fi

    if [ "$(od -An -tx1 -N8 "$icon_line" | tr -d ' \n')" = "89504e470d0a1a0a" ]; then
      echo "[PASS] T02 desktop Icon target has PNG signature"
    else
      echo "[FAIL] T02 desktop Icon target is not a PNG"
      exit 1
    fi

    echo "[PASS] T02 autofirmaJars installs readable non-empty lib/Autofirma/Autofirma.png"

    ${check "T04 description non-empty" (meta.description != "")}
    ${check "T04 homepage non-empty" (meta.homepage != "")}
    ${check "T04 license list non-empty" (meta.license != [ ])}
    ${check "T04 platforms non-empty" (meta.platforms != [ ])}
    ${check "T04 mainProgram non-empty" (meta.mainProgram != "")}
    ${check "T04 maintainers non-empty" (meta.maintainers != [ ])}

    ${check "T05 sourceProvenance exact [binaryBytecode binaryNativeCode]" (
      meta.sourceProvenance == [
        lib.sourceTypes.binaryBytecode
        lib.sourceTypes.binaryNativeCode
      ]
    )}
    ${check "T05 license exact OR [gpl2Plus eupl11]" (
      meta.license == lib.licenses.OR [
        lib.licenses.gpl2Plus
        lib.licenses.eupl11
      ]
    )}
    ${check "T05 mainProgram equals autofirma" (meta.mainProgram == "autofirma")}
    ${check "T05 platforms equals x86_64-linux" (meta.platforms == [ "x86_64-linux" ])}
    ${check "T05 maintainers non-empty" (meta.maintainers != [ ])}
    ${check "T05 description preserved" (
      meta.description == "Spanish government electronic signature application"
    )}
    ${check "T05 homepage preserved" (
      meta.homepage == "https://firmaelectronica.gob.es/Home/Descargas.html"
    )}

    mkdir -p $out
    echo "autofirma installed checks passed" > $out/result
  ''
