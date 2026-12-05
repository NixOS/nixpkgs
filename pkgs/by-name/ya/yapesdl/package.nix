{
  lib,
  SDL2,
  fetchFromGitHub,
  pkg-config,
  stdenv,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "yapesdl";
  version = "0.81.1";

  src = fetchFromGitHub {
    owner = "calmopyrin";
    repo = "yapesdl";
    rev = "v${finalAttrs.version}";
    hash = "sha256-vCScQmkODKZKbvrauuR9WNTjjKEvlomfzB0QifHxSVs=";
  };

  # The Xcode resources directory yapeSDL clashes with the yapesdl binary on
  # case-insensitive file systems; the Makefile build doesn't use it
  postPatch = lib.optionalString stdenv.hostPlatform.isDarwin ''
    rm -r yapeSDL
  '';

  nativeBuildInputs = [
    SDL2
    pkg-config
  ];

  buildInputs = [
    SDL2
  ];

  makeFlags = [ "CC=${stdenv.cc.targetPrefix}c++" ];

  outputs = [
    "out"
    "doc"
  ];

  strictDeps = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 yapesdl -t ''${!outputBin}/bin/
    install -Dm755 README.SDL -t ''${!outputDoc}/share/doc/yapesdl/
    runHook postInstall
  '';

  meta = {
    homepage = "http://yape.plus4.net/";
    description = "Multiplatform Commodore 64 and 264 family emulator";
    changelog = "https://github.com/calmopyrin/yapesdl/releases/tag/${finalAttrs.src.rev}";
    license = lib.licenses.gpl2Plus;
    mainProgram = "yapesdl";
    maintainers = with lib.maintainers; [ iedame ];
    platforms = lib.platforms.unix;
  };
})
