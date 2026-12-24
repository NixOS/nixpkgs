{
  lib,
  stdenv,
  fetchFromGitHub,
  meson,
  ninja,
  pkg-config,
  SDL2,
  SDL2_ttf,
  ffmpeg-headless,
  libpng,
  libsndfile,
  versionCheckHook,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "ai5-sdl2";
  version = "1.5.0";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "nunuhara";
    repo = "ai5-sdl2";
    tag = finalAttrs.version;
    fetchSubmodules = true;
    hash = "sha256-Z/6uHhBbAvhrL1RETXDWfVwf3Ku0575T5OGaBx4XyaU=";
  };

  # Fix "use of undeclared identifier 'PATH_MAX'" on darwin
  # https://github.com/nunuhara/ai5-sdl2/pull/14, remove once merged and released
  patches = [ ./include-limits.patch ];

  postPatch = ''
    substituteInPlace version.h.in \
      --replace-fail "@VCS_TAG@" "${finalAttrs.version}"
  '';

  nativeBuildInputs = [
    meson
    ninja
    pkg-config
  ];

  buildInputs = [
    SDL2
    SDL2_ttf
    ffmpeg-headless
    libpng
    libsndfile
  ];

  mesonBuildType = "release";

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Implementation of elf's AI5WIN game engine";
    homepage = "https://github.com/nunuhara/ai5-sdl2";
    changelog = "https://github.com/nunuhara/ai5-sdl2/blob/${finalAttrs.src.tag}/VERSION.md";
    license = with lib.licenses; [
      gpl2Plus
      asl20 # Kosugi-Regular.ttf
      lgpl21Plus # wine_tahoma.ttf
      ofl # DotGothic16-Regular.ttf, NotoSansJP-Thin.ttf
    ];
    maintainers = with lib.maintainers; [ iedame ];
    mainProgram = "ai5";
    platforms = lib.platforms.unix;
  };
})
