{
  lib,
  clangStdenv,
  fetchFromGitHub,
  nix-update-script,

  # nativeBuildInputs
  cmake,
  darwin,
  ninja,
  pkg-config,
  python3,
  writableTmpDirAsHomeHook,

  # buildInputs
  alsa-lib,
  fontconfig,
  freetype,
  libxcursor,
  libxext,
  libxi,
  libxinerama,
  libxrandr,
  libjack2,
  lv2,
}:

clangStdenv.mkDerivation (finalAttrs: {
  pname = "zlcompressor";
  version = "0.6.1";

  src = fetchFromGitHub {
    owner = "ZL-Audio";
    repo = "ZLCompressor";
    tag = finalAttrs.version;
    hash = "sha256-jDa6idXiLm8y2svdiC0vZLcopfoBe8mFAGcY3SCwHyA=";
    fetchSubmodules = true;
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    cmake
    ninja
    pkg-config
    python3
    writableTmpDirAsHomeHook
  ]
  ++ lib.optionals clangStdenv.hostPlatform.isDarwin [ darwin.sigtool ];

  buildInputs = [
    fontconfig
    freetype
    lv2
  ]
  ++ lib.optionals clangStdenv.hostPlatform.isLinux [
    alsa-lib
    libxcursor
    libxext
    libxi
    libxinerama
    libxrandr
    libjack2
  ];

  # JUCE dlopen's these at runtime, crashes without them
  # -lXi is essential: JUCE requests the unversioned
  # "libXi.so", which no host has already loaded, and when that dlopen fails
  # JUCE still believes XInput2 is present (the stub for the missing
  # XIQueryVersion returns 0, which equals Success), so it discards all core
  # pointer events and the GUI stops responding to the mouse entirely.
  env = lib.optionalAttrs clangStdenv.hostPlatform.isLinux {
    NIX_LDFLAGS = toString [
      "-lX11"
      "-lXext"
      "-lXi"
      "-lXcursor"
      "-lXinerama"
      "-lXrandr"
    ];
    NIX_CFLAGS_COMPILE = toString [
      # juce, compiled in this build as part of a Git submodule, uses `-flto` as
      # a Link Time Optimization flag, and instructs the plugin compiled here to
      # use this flag to. This breaks the build for us. Using _fat_ LTO allows
      # successful linking while still providing LTO benefits. If our build of
      # `juce` was used as a dependency, we could have patched that `-flto` line
      # in our juce's source, but that is not possible because it is used as a
      # Git Submodule.
      "-ffat-lto-objects"
    ];
  };

  cmakeFlags = [
    # see: https://github.com/ZL-Audio/ZlEqualizer#clone-and-build
    (lib.cmakeFeature "KFR_ARCHS" (
      if clangStdenv.hostPlatform.isAarch64 then "neon64" else "sse2;avx;avx2"
    ))
    (lib.cmakeBool "ZL_JUCE_COPY_PLUGIN" false)
    # Highway is vendored as a submodule and built in single-target static
    # dispatch mode (HWY_COMPILE_ONLY_STATIC), so exactly one SIMD target must
    # be picked at build time. Accepted values: SSE2 / SSE4 / AVX2 / NEON.
    #
    # We pick SSE2 on x86_64 because that's the only SIMD extension guaranteed
    # by nixpkgs' baseline x86_64-linux platform.
    # Users who know their CPU supports more can opt in per-package:
    #
    #   zlcompressor.overrideAttrs (old: {
    #     cmakeFlags = (old.cmakeFlags or []) ++ [ "-DZL_HWY_STATIC_TARGET=AVX2" ];
    #   })
    (lib.cmakeFeature "ZL_HWY_STATIC_TARGET" (
      if clangStdenv.hostPlatform.isAarch64 then "NEON" else "SSE2"
    ))
    # set the version for in the settings screen.
    (lib.cmakeFeature "FOOBAR_VERSION" "${finalAttrs.version}")
  ];

  installPhase = ''
    runHook preInstall
  ''
  + lib.optionalString clangStdenv.hostPlatform.isLinux ''
    mkdir -p $out/lib/{lv2,vst3}
    mkdir -p $out/bin/
    cp -r "ZLCompressor_artefacts/Release/LV2/ZL Compressor.lv2" $out/lib/lv2/
    cp -r "ZLCompressor_artefacts/Release/VST3/ZL Compressor.vst3" $out/lib/vst3/
    install -Dm755 "ZLCompressor_artefacts/Release/Standalone/ZL Compressor" $out/bin/
  ''
  + lib.optionalString clangStdenv.hostPlatform.isDarwin ''
    mkdir -p $out/Applications
    cp -r ZLCompressor_artefacts/Release/{AU,VST3} $out/
    cp -r ZLCompressor_artefacts/Release/Standalone/* $out/Applications/
  ''
  + ''
    runHook postInstall
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    homepage = "https://zl-audio.github.io/plugins/zlcompressor/";
    changelog = "https://github.com/ZL-Audio/ZLCompressor/releases/tag/${finalAttrs.version}";
    description = "Versatile compressor plugin for VST3, LV2 and standalone";
    license = lib.licenses.agpl3Plus;
    maintainers = with lib.maintainers; [
      magnetophon
    ];
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
})
