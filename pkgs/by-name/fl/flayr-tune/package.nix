{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  git,
  pkg-config,
  alsa-lib,
  fontconfig,
  freetype,
  libGL,
  libx11,
  libxcomposite,
  libxcursor,
  libxext,
  libxinerama,
  libxrandr,
  libxrender,
  xorgproto,
  nix-update-script,
  patchelf,
  writableTmpDirAsHomeHook,
}:

let
  juce-src = fetchFromGitHub {
    owner = "juce-framework";
    repo = "JUCE";
    tag = "8.0.16-security";
    hash = "sha256-VTEKQOjC4q8xUZ7pO5xC671EVVTQKHvVD6ggr/nylD0=";
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "flayr-tune";
  version = "1.3.1";

  src = fetchFromGitHub {
    owner = "FlayrLabs";
    repo = "flayr-tune";
    tag = "v${finalAttrs.version}";
    hash = "sha256-h2BaSTHSEGFYdJPKvc8Z0OZHDF09Nf2UqCjUFO4LG2M=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  postUnpack = ''
    cp -r ${juce-src} "$sourceRoot/juce"
    chmod -R u+w "$sourceRoot/juce"
    for patch in "$sourceRoot"/patches/*.patch; do
      patch -p1 -d "$sourceRoot/juce" < "$patch"
    done
  '';

  nativeBuildInputs = [
    cmake
    git
    patchelf
    pkg-config
    writableTmpDirAsHomeHook
  ];

  buildInputs = [
    alsa-lib
    fontconfig
    freetype
    libGL
    libx11
    libxcomposite
    libxcursor
    libxext
    libxinerama
    libxrandr
    libxrender
    xorgproto
  ];

  cmakeFlags = [
    (lib.cmakeBool "FLAYR_TUNE_COPY_AFTER_BUILD" false)
  ];

  preConfigure = ''
    cmakeFlagsArray+=(
      "-DFETCHCONTENT_SOURCE_DIR_JUCE=$PWD/juce"
    )
  '';

  env = {
    # JUCE, built in-tree, passes `-flto` to the plugins; fat LTO objects
    # keep linking working.
    NIX_CFLAGS_COMPILE = "-ffat-lto-objects";
    NIX_LDFLAGS = toString [
      "-lX11"
      "-lXext"
      "-lXcursor"
      "-lXinerama"
      "-lXrandr"
      "-lXrender"
    ];
  };

  doCheck = true;

  checkPhase = ''
    runHook preCheck

    # juce_patch_check requires a git repository for JUCE_DIR.
    # release_verify_test is only meant for CI asset verification with gh.
    ctest -E "juce_patch_check|release_verify_test" --output-on-failure

    runHook postCheck
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/lib/vst3 $out/lib/lv2
    cp -r "FlayrTune_artefacts/Release/VST3/Flayr Tune.vst3" $out/lib/vst3/
    cp -r "FlayrTune_artefacts/Release/LV2/Flayr Tune.lv2" $out/lib/lv2/

    runHook postInstall
  '';

  postFixup = ''
    find "$out" -name '*.so' -exec patchelf --add-rpath "${
      lib.makeLibraryPath [
        libx11
        libxcursor
        libxext
        libxinerama
        libxrandr
        libxrender
        libGL
      ]
    }" {} +
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Real-time pitch correction audio plug-in (VST3, LV2)";
    homepage = "https://github.com/FlayrLabs/flayr-tune";
    license = with lib.licenses; [
      agpl3Plus
      mit
      isc
    ];
    maintainers = with lib.maintainers; [ eymeric ];
    platforms = lib.platforms.linux;
  };
})
