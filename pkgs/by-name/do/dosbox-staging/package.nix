{
  lib,
  stdenv,
  fetchFromGitHub,
  SDL2,
  SDL2_image,
  alsa-lib,
  asio,
  cmake,
  fluidsynth,
  gtest,
  iir1,
  libGL,
  libmt32emu,
  libogg,
  libpng,
  libslirp,
  libtiff,
  libwebp,
  libx11,
  libxi,
  nix-update-script,
  nuked-sc55-clap,
  opusfile,
  pkg-config,
  speexdsp,
  versionCheckHook,
  zlib-ng,
  withNukedSc55 ? lib.meta.availableOn stdenv.hostPlatform nuked-sc55-clap,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "dosbox-staging";
  version = "0.83.1";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "dosbox-staging";
    repo = "dosbox-staging";
    tag = "v${finalAttrs.version}";
    hash = "sha256-fTtNg6NSmsFTozmDKuvX0PnAT3b49DRMQh/XFJx6aFU=";
    leaveDotGit = true;

    postFetch = ''
      git -C $out rev-parse --short=5 HEAD > $out/COMMIT
      rm -rf $out/.git
    '';
  };

  outputs = [
    "out"
    "man"
  ];

  patches = [
    # Fix building with system libraries, https://github.com/dosbox-staging/dosbox-staging/pull/5046
    ./fix-system-libs.patch
  ];

  postPatch = ''
    substituteInPlace CMakeLists.txt \
      --replace-fail 'set(BUILD_GIT_HASH "?")' "set(BUILD_GIT_HASH \"$(cat COMMIT)\")"

    substituteInPlace cmake/add_install_rules.cmake \
      --replace-fail 'if (DOSBOX_PLATFORM_LINUX)' 'if (DOSBOX_PLATFORM_LINUX OR DOSBOX_PLATFORM_MACOS)'

    substituteInPlace src/network/ethernet_slirp.cpp \
      --replace-fail '"libslirp.so.0"' '"${lib.getLib libslirp}/lib/libslirp.so.0"' \
      --replace-fail '"libslirp.dylib"' '"${lib.getLib libslirp}/lib/libslirp.dylib"'
  '';

  nativeBuildInputs = [
    cmake
    pkg-config
  ];

  buildInputs = [
    SDL2
    SDL2_image
    asio
    fluidsynth
    iir1
    libGL
    libmt32emu
    libogg
    libpng
    libtiff
    libwebp
    opusfile
    speexdsp
    zlib-ng
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    alsa-lib
    libx11
    libxi
  ];

  cmakeFlags = [
    (lib.cmakeBool "USE_SYSTEM_LIBS" true)
    (lib.cmakeBool "OPT_TESTS" finalAttrs.finalPackage.doCheck)
    (lib.cmakeBool "OPT_XINPUT" stdenv.hostPlatform.isLinux)
  ];

  doCheck = true;

  checkInputs = [
    gtest
  ];

  postInstall = ''
    ln -s dosbox $out/bin/dosbox-staging
    ln -s dosbox.1 $man/share/man/man1/dosbox-staging.1
    substituteInPlace $out/share/applications/org.dosbox_staging.dosbox_staging.desktop \
      --replace-fail "Exec=dosbox" "Exec=dosbox-staging"
  ''
  + lib.optionalString withNukedSc55 ''
    mkdir -p $out/share/dosbox-staging/plugins
    ln -s ${nuked-sc55-clap}/lib/clap/Nuked-SC55.clap $out/share/dosbox-staging/plugins/
  '';

  doInstallCheck = true;

  nativeInstallCheckInputs = [
    versionCheckHook
  ];

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--version-regex"
      "^v([0-9.]+)$"
    ];
  };

  meta = {
    description = "Modernized DOS emulator; DOSBox fork";
    longDescription = ''
      DOSBox Staging is an attempt to revitalize DOSBox's development
      process. It's not a rewrite, but a continuation and improvement on the
      existing DOSBox codebase while leveraging modern development tools and
      practices.
    '';
    homepage = "https://dosbox-staging.github.io/";
    changelog = "https://github.com/dosbox-staging/dosbox-staging/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl2Plus;
    maintainers = with lib.maintainers; [
      Zaechus
      keenanweaver
    ];
    platforms = lib.platforms.unix;
    mainProgram = "dosbox-staging";
    priority = 101;
  };
})
