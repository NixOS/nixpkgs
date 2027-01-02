{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  pkg-config,
  ninja,
  yasm,
  libdovi,
  hdr10plus,
  gitUpdater,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "svt-av1-hdr";
  version = "4.3.2";

  src = fetchFromGitHub {
    owner = "juliobbv-p";
    repo = "svt-av1-hdr";
    tag = "v${finalAttrs.version}";
    hash = "sha256-0lGlUFHb8k1KAr8V9jIipn6m63o5x5DSoa2CmCTfEYo=";
  };

  outputs = [
    "out"
    "dev"
  ];

  strictDeps = true;
  __structuredAttrs = true;

  cmakeBuildType = "Release";

  cmakeFlags = [
    (lib.cmakeBool "LIBDOVI_FOUND" true)
    (lib.cmakeBool "LIBHDR10PLUS_RS_FOUND" true)
  ];

  nativeBuildInputs = [
    cmake
    pkg-config
    ninja
  ]
  ++ lib.optionals stdenv.hostPlatform.isx86_64 [
    yasm
  ];

  buildInputs = [
    libdovi
    hdr10plus
  ];

  # CMake LTO check
  preConfigure = ''
    prependToVar cmakeFlags "-DCMAKE_C_COMPILER_AR=$(command -v $AR)"
    prependToVar cmakeFlags "-DCMAKE_C_COMPILER_RANLIB=$(command -v $RANLIB)"
    prependToVar cmakeFlags "-DCMAKE_CXX_COMPILER_AR=$(command -v $AR)"
    prependToVar cmakeFlags "-DCMAKE_CXX_COMPILER_RANLIB=$(command -v $RANLIB)"
  '';

  passthru.updateScript = gitUpdater { rev-prefix = "v"; };

  meta = {
    homepage = "https://github.com/juliobbv-p/svt-av1-hdr";
    description = "Scalable Video Technology AV1 Encoder and Decoder";

    longDescription = ''
      SVT-AV1-HDR is the Scalable Video Technology for AV1 (SVT-AV1 Encoder)
      with perceptual enhancements for psychovisually optimal SDR and HDR AV1 encoding.
      The goal is to create the best encoding implementation for perceptual quality with AV1,
      with additional optimizations for HDR encoding and content with film grain.
    '';

    license = with lib.licenses; [
      aom
      bsd3
    ];
    platforms = lib.platforms.unix;
    maintainers = with lib.maintainers; [
      ccicnce113424
      claraphyll
    ];
    mainProgram = "SvtAv1EncApp";
  };
})
