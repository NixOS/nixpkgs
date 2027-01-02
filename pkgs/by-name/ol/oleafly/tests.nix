{
  lib,
  runCommand,
  desktop-file-utils,
  jq,
  patchelf,
  sqlite,
  package,
}:

runCommand "oleafly-install-check"
  {
    nativeBuildInputs = [
      desktop-file-utils
      jq
      patchelf
    ];
  }
  ''
    export HOME="$TMPDIR/home"
    mkdir -p "$HOME"

    test -e ${package.tests.toolchain}
    test -e ${package.tests.templates}

    ${package}/bin/oleafly --version | grep -F '${package.version}'
    test -x ${package}/bin/oleafly-desktop
    test -x ${package}/bin/oleafly-cli
    docDir="${package}/share/doc/oleafly"
    bundleLicenses="${package}/lib/Oleafly/resources/licenses"
    for notice in LICENSE NOTICE THIRD_PARTY_LICENSES.md; do
      cmp "${package.src}/$notice" "$docDir/$notice"
    done
    grep -F 'Update Oleafly through Nix' "$docDir/NIXPKGS.md"
    cmp "$docDir/NIXPKGS.md" "$bundleLicenses/NIXPKGS.md"
    cmp "$docDir/pandoc-COPYING.md" "$bundleLicenses/pandoc-COPYING.md"
    test -s "$docDir/pandoc-COPYING.md"
    test ! -e "$bundleLicenses/pandoc-3.9.0.2-SOURCE.md"
    test ! -e "$bundleLicenses/tinymist-0.15.8-LICENSE"

    for notice in d2/LICENSE grommet-icons/LICENSE harper.js/LICENSE pdfjs-dist/LICENSE \
      pdfjs-dist/wasm/LICENSE_JBIG2 pdfjs-dist/wasm/LICENSE_OPENJPEG \
      pdfjs-dist/wasm/LICENSE_QCMS SOURCES.md \
      excalidraw/{LICENSE,harfbuzzjs-LICENSE,harfbuzz-COPYING,fonteditor-core-LICENSE,woff2-LICENSE,brotli-LICENSE} \
      hunspell-asm/{LICENSE,hunspell-NOTICE,hunspell-COPYING,hunspell-COPYING.LESSER,hunspell-COPYING.MPL} \
      pica/LICENSE csl/README.md unimath/LPPL-1.3c.txt whisper.cpp/LICENSE \
      excalidraw/fonts/{README.md,Cascadia-OFL.txt,LiberationSans-OFL.txt,Assistant-OFL.txt,Lilita-OFL.txt,Nunito-OFL.txt,Virgil-OFL.md,Xiaolai-OFL.txt} \
      dictionaries/{de_DE,en_AU,en_GB,en_US,fr_FR}/LICENSE; do
      test -s "$docDir/third-party/$notice"
    done
    vendorEndpoint=$(jq -er '.plugins.updater.endpoints[0]' "${package.src}/src-tauri/tauri.conf.json")
    # Scan the actual Tauri ELF, not the GApps wrapper.
    if grep -aFq "$vendorEndpoint" "${package}/bin/.oleafly-desktop-wrapped"; then
      echo 'Vendor updater endpoint embedded in the desktop binary' >&2
      exit 1
    fi
    # Both installed ELFs must link to the shared SQLite from this package set.
    for binary in "${package}/bin/.oleafly-"{desktop,cli}-wrapped; do
      patchelf --print-needed "$binary" | grep -Ex 'libsqlite3[.]so([.][0-9]+)*'
      patchelf --print-rpath "$binary" | tr ':' '\n' | grep -Fx '${lib.getLib sqlite}/lib'
    done
    find ${package}/share/applications -name '*.desktop' -print0 \
      | xargs -0 -r desktop-file-validate
    for entry in "${package}"/share/applications/*.desktop \
      "${package}"/share/kio/servicemenus/*.desktop \
      "${package}"/share/nemo/actions/*.nemo_action; do
      grep -F 'Exec=${package}/bin/oleafly-desktop ' "$entry"
    done

    # The sidecars must stay direct symlinks into their own Nix closures.
    for tool in tectonic typst pandoc; do
      test -L "${package}/libexec/oleafly/$tool"
    done
    test -L "${package}/bin/tectonic-biber"
    ${package}/libexec/oleafly/tectonic --version
    ${package}/libexec/oleafly/typst --version
    ${package}/bin/tectonic-biber --version
    printf '# Test\n' | ${package}/libexec/oleafly/pandoc -f markdown -t html | grep -F '<h1'

    # Exercise the packaged Typst executable offline without requiring fonts.
    printf '#rect(width: 10pt, height: 10pt)\n' > smoke.typ
    ${package}/libexec/oleafly/typst compile smoke.typ smoke.pdf
    test -s smoke.pdf

    # Instantiate a real bundled (read-only store) template, then overwrite its
    # main document as the GUI's research-project creation does.
    ${package}/bin/oleafly new "$PWD/project" --template blank-typst \
      --name "Template smoke" --no-git --json --no-input > new-project.json
    jq -e '.ok == true' new-project.json
    test -w project/main.typ
    printf '#rect(width: 10pt, height: 10pt)\n' > project/main.typ

    # Test the application's own engine discovery and build pipeline too.
    ${package}/bin/oleafly build -C "$PWD/project" --main main.typ \
      --offline --json --no-input -o "$PWD/cli-smoke.pdf"
    test -s cli-smoke.pdf

    # The embedded default, installed catalog and actual compiler must agree.
    version=$(jq -r '.typst.bundled' ${package}/share/oleafly/typst-toolchain.json)
    ${package}/bin/oleafly config get --global typst.default_version --json \
      | jq -e --arg version "$version" '.ok == true and .value == $version'
    ${package}/libexec/oleafly/typst --version | grep -F "typst $version "
    ${package}/bin/oleafly typst versions --json \
      | jq -e --arg version "$version" '
        .ok == true and .typst.bundledVersion == $version and
        (.typst.versions | all(.downloadBytes == null))'
    if ${package}/bin/oleafly typst install 999.0.0 --json --no-input > download.json; then
      echo "The distribution build offered a vendor toolchain download" >&2
      exit 1
    fi
    jq -e '.ok == false and .error.code == "typst_toolchain.not_offered"' download.json

    jq -n --arg version "$version" '{name: "smoke", engine: "typst",
      main_doc: "main.typ", typst: {version: $version}}' > project/project.json
    ${package}/bin/oleafly build -C "$PWD/project" --offline --json --no-input \
      -o "$PWD/pinned-smoke.pdf"
    test -s pinned-smoke.pdf

    jq '.typst.version = "999.0.0"' project/project.json > project/pin.json
    mv project/pin.json project/project.json
    if ${package}/bin/oleafly build -C "$PWD/project" --offline --json --no-input \
      > wrong-pin.json; then
      echo "An unavailable Typst pin silently used the packaged compiler" >&2
      exit 1
    fi
    jq -e '.ok == false and .error.kind == "missing_tool" and
      (.error.message | contains("999.0.0"))' wrong-pin.json
    touch "$out"
  ''
