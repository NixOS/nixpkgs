{
  lib,
  stdenv,
  fetchFromGitHub,
  SDL2,
  SDL2_mixer,
  cmake,
  freetype,
  gtest,
  libGL,
  libpng,
  libvlc,
  libvorbis,
  libx11,
  ninja,
  nix-update-script,
  openal,
  pkg-config,
  python3,
  versionCheckHook,
  zlib,
  # the GLES backend on rpi is untested as I don't have the hardware
  backend ? if stdenv.hostPlatform.isx86 then "OpenGL" else "GLES",
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "gemrb";
  version = "0.9.6.1";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "gemrb";
    repo = "gemrb";
    tag = "v${finalAttrs.version}";
    hash = "sha256-vomS+mEpydL9VGWN2rx9vTCleZ88K83qGXqSEYt4R4E=";
  };

  # throws when en_US.UTF-8 is missing
  postPatch = ''
    substituteInPlace gemrb/core/Strings/UTF8Comparison.cpp \
      --replace-fail 'en_US.UTF-8' 'C.UTF-8'
  '';

  nativeBuildInputs = [
    cmake
    ninja
    pkg-config
  ];

  buildInputs = [
    SDL2
    SDL2_mixer
    freetype
    libGL
    libpng
    libvlc
    libvorbis
    libx11
    openal
    python3
    zlib
  ];

  cmakeFlags = [
    (lib.cmakeFeature "EXAMPLE_CONF_DIR" "${placeholder "out"}/share/doc/gemrb/examples")
    (lib.cmakeFeature "OPENGL_BACKEND" backend)
    (lib.cmakeFeature "SYSCONF_DIR" "/etc")
    (lib.cmakeBool "USE_TESTS" finalAttrs.finalPackage.doCheck)
  ];

  doCheck = true;
  checkInputs = [ gtest ];

  # tests write to the demo directory
  preCheck = ''
    export SDL_VIDEODRIVER=dummy
    cp -r ../demo demo
    substituteInPlace tester.cfg --replace-fail source/demo source/build/demo
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Reimplementation of the Infinity Engine, used by games such as Baldur's Gate";
    longDescription = ''
      GemRB (Game engine made with pre-Rendered Background) is a portable
      open-source implementation of Bioware's Infinity Engine. It was written to
      support pseudo-3D role playing games based on the Dungeons & Dragons
      ruleset (Baldur's Gate and Icewind Dale series, Planescape: Torment).
    '';
    homepage = "https://gemrb.org/";
    changelog = "https://github.com/gemrb/gemrb/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl2Plus;
    maintainers = with lib.maintainers; [ peterhoeg ];
    platforms = lib.platforms.linux;
    mainProgram = "gemrb";
  };
})
