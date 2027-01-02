{
  lib,
  stdenv,
  python3Packages,
  fetchFromGitHub,
  drawio,
  drawio-headless,
  pandoc,
  runCommand,
  texliveTeTeX,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "pandoc-drawio-filter";
  version = "1.2";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "tfc";
    repo = "pandoc-drawio-filter";
    tag = finalAttrs.version;
    hash = "sha256-Xe+WhlMu8p+pa/c+oe3yuvqKYx6FTjxHlAhE4GRacF0=";
  };

  build-system = [ python3Packages.setuptools ];

  dependencies = [ python3Packages.pandocfilters ];

  makeWrapperArgs = [
    "--prefix"
    "PATH"
    ":"
    (lib.makeBinPath [
      (if stdenv.hostPlatform.isLinux then drawio-headless else drawio)
    ])
  ];

  nativeCheckInputs = [ python3Packages.pytestCheckHook ];

  passthru.tests.example-doc =
    runCommand "${finalAttrs.pname}-example-doc.pdf"
      {
        nativeBuildInputs = [
          pandoc
          finalAttrs.finalPackage
          texliveTeTeX
        ];
      }
      ''
        cp -r ${finalAttrs.src}/example/* .
        ${lib.optionalString stdenv.hostPlatform.isDarwin ''
          # Electron needs a writable user data directory and cannot start
          # its renderer sandbox under the Darwin build user.
          export CFFIXED_USER_HOME="$TMPDIR"
          export ELECTRON_DISABLE_SANDBOX=1
        ''}
        pandoc -F pandoc-drawio example.md -T pdf -o $out
        # Pandoc can substitute the alt text if the export failed.
        test -s example.pdf
      '';

  meta = {
    homepage = "https://github.com/tfc/pandoc-drawio-filter";
    description = "Pandoc filter which converts draw.io diagrams to PDF";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ tfc ];
    mainProgram = "pandoc-drawio";
    inherit (drawio.meta) platforms;
  };
})
