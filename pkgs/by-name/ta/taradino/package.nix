{
  lib,
  stdenv,
  fetchFromGitHub,
  nix-update-script,
  ninja,
  cmake,
  SDL2,
  SDL2_mixer,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "taradino";
  version = "20261129";

  src = fetchFromGitHub {
    owner = "fabiangreffrath";
    repo = "taradino";
    tag = finalAttrs.version;
    hash = "sha256-Cbe/fLIPxhZ0E9XVmtLuyv+7j4iw1mbzy7O7Qgk6dcE=";
  };

  strictDeps = true;
  __structuredAttrs = true;
  nativeBuildInputs = [
    cmake
    ninja
  ];

  buildInputs = [
    SDL2
    SDL2_mixer
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "SDL2 port of Rise of the Triad";
    mainProgram = "taradino";
    homepage = "https://github.com/fabiangreffrath/taradino";
    license = with lib.licenses; [ gpl2Plus ];
    maintainers = with lib.maintainers; [ marcin-serwin ];
    platforms = lib.platforms.all;
  };
})
