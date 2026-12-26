{
  stdenv,
  lib,
  fetchFromGitHub,
  bashNonInteractive,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "mo";
  version = "4.1.1";

  src = fetchFromGitHub {
    owner = "tests-always-included";
    repo = "mo";
    rev = finalAttrs.version;
    hash = "sha256-Bp5ssRSvd0RNpXHlAAvgYT111cJSeb21Kxm5KiRk3S4=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  # Shebang of bin/mo
  buildInputs = [ bashNonInteractive ];

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin
    cp mo $out/bin/.

    runHook postInstall
  '';

  meta = {
    description = "Moustache templates for Bash";
    homepage = "https://github.com/tests-always-included/mo";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ sheepforce ];
    mainProgram = "mo";
  };
})
