{
  lib,
  stdenv,
  python3Packages,
  fetchFromGitHub,
  drawio-headless,
  pandoc,
  runCommand,
  texliveTeTeX,
}:

let
  version = "1.1";

  src = fetchFromGitHub {
    owner = "tfc";
    repo = "pandoc-drawio-filter";
    rev = version;
    sha256 = "sha256-2XJSAfxqEmmamWIAM3vZqi0mZjUUugmR3zWw8Imjadk=";
  };

  pandoc-drawio-filter = python3Packages.buildPythonApplication {
    format = "setuptools";
    pname = "pandoc-drawio-filter";

    inherit src version;

    propagatedBuildInputs = [
      drawio-headless
      python3Packages.pandocfilters
    ];

    passthru.tests.example-doc =
      let
        env = {
          nativeBuildInputs = [
            pandoc
            pandoc-drawio-filter
            texliveTeTeX
          ];
        };
      in
      runCommand "$pandoc-drawio-filter-example-doc.pdf" env ''
        cp -r ${src}/example/* .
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
    };
  };

in

pandoc-drawio-filter
