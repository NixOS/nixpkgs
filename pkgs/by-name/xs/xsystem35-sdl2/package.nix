{
  lib,
  stdenv,
  fetchFromGitHub,
  asciidoctor,
  cmake,
  gettext,
  pkg-config,
  cjson,
  freetype,
  libintl,
  libwebp,
  portmidi,
  sdl3,
  sdl3-mixer,
  zlib,
  versionCheckHook,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "xsystem35-sdl2";
  version = "2.21.0";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "kichikuou";
    repo = "xsystem35-sdl2";
    tag = "v${finalAttrs.version}";
    hash = "sha256-vaA0GffiEsLoUNlq39W/jsQU9i1GGcmidl3A9uMmypc=";
  };

  nativeBuildInputs = [
    asciidoctor
    cmake
    gettext
    pkg-config
  ];

  buildInputs = [
    cjson
    freetype
    libintl
    libwebp
    portmidi
    sdl3
    sdl3-mixer
    zlib
  ];

  cmakeFlags = [ (lib.cmakeFeature "XSYSTEM35_SDL_VERSION" "3") ];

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
