{
  lib,
  stdenv,
  fetchFromGitHub,
}:

stdenv.mkDerivation {
  pname = "autobright-ctl";
  version = "0-unstable-2026-12-24";

  src = fetchFromGitHub {
    owner = "NikoPit";
    repo = "autobright-ctl";
    rev = "ecc7853a125b08033642cbbbfd4d45c8146f4cf2";
    hash = "sha256-7gnHwiSD9NQhOU624L5qzL2ko20QOtPHrnCWpIQ7zEo=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  buildPhase = ''
    runHook preBuild
    $CC -fobjc-arc -o autobright-ctl autobright-ctl.m -framework Foundation
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    install -Dm755 autobright-ctl "$out/bin/autobright-ctl"
    runHook postInstall
  '';

  meta = {
    description = "CLI tool to toggle macOS auto-brightness";
    homepage = "https://github.com/NikoPit/autobright-ctl";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.NikoPit ];
    platforms = lib.platforms.darwin;
    mainProgram = "autobright-ctl";
  };
}
