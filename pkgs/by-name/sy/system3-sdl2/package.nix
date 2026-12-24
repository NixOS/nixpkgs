{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  pkg-config,
  SDL2,
  SDL2_ttf,
  libx11,
  nlohmann_json,
  rtmidi,
  versionCheckHook,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "system3-sdl2";
  version = "1.8.0";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "kichikuou";
    repo = "system3-sdl2";
    tag = "v${finalAttrs.version}";
    fetchSubmodules = true;
    hash = "sha256-LvxxeX8y+9dg7mc9cAMs95RHq/Hlm/HDyOi49VG9WGU=";
  };

  nativeBuildInputs = [
    cmake
    pkg-config
  ];

  buildInputs = [
    SDL2
    SDL2_ttf
    nlohmann_json
    rtmidi
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ libx11 ];

  # RtMidi 6.0.0 aborts when CoreMIDI is unavailable, as in the darwin sandbox
  doCheck = stdenv.buildPlatform.canExecute stdenv.hostPlatform && !stdenv.hostPlatform.isDarwin;

  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "-version";
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Implementation of AliceSoft's System 1-3 game engines";
    homepage = "https://github.com/kichikuou/system3-sdl2";
    changelog = "https://github.com/kichikuou/system3-sdl2/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = with lib.licenses; [
      gpl2Only
      asl20 # MTLc3m.ttf
    ];
    maintainers = with lib.maintainers; [ iedame ];
    mainProgram = "system3";
    platforms = lib.platforms.unix;
  };
})
