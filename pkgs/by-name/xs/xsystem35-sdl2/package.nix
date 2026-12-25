{
  lib,
  stdenv,
  fetchFromGitHub,
  asciidoctor,
  cmake,
  gettext,
  pkg-config,
  SDL2,
  SDL2_mixer,
  cjson,
  freetype,
  libintl,
  libwebp,
  portmidi,
  zlib,
  versionCheckHook,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "xsystem35-sdl2";
  version = "2.20.0";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "kichikuou";
    repo = "xsystem35-sdl2";
    tag = "v${finalAttrs.version}";
    hash = "sha256-tC6YlrFMbADMjpy/zInXmiYxGp6WT5jjc5qV3kW/9Wk=";
  };

  nativeBuildInputs = [
    asciidoctor
    cmake
    gettext
    pkg-config
  ];

  buildInputs = [
    SDL2
    SDL2_mixer
    cjson
    freetype
    libintl
    libwebp
    portmidi
    zlib
  ];

  doCheck = stdenv.buildPlatform.canExecute stdenv.hostPlatform;

  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "-version";
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Implementation of AliceSoft's System 3.x game engine";
    homepage = "https://github.com/kichikuou/xsystem35-sdl2";
    changelog = "https://github.com/kichikuou/xsystem35-sdl2/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = with lib.licenses; [
      gpl2Plus
      asl20 # MTLc3m.ttf
      ipa # mincho.ttf
    ];
    maintainers = with lib.maintainers; [ iedame ];
    mainProgram = "xsystem35";
    platforms = lib.platforms.unix;
  };
})
