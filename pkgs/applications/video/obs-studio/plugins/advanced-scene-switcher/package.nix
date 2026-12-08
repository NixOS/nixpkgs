{
  lib,
  fetchFromGitHub,
  nix-update-script,

  cmake,
  cudaPackages,
  ninja,

  alsa-lib,
  asio,
  curl,
  libremidi,
  nlohmann_json,
  obs-studio,
  opencv,
  procps,
  qt6,
  stdenv,
  websocketpp,
  libxscrnsaver,
  libusb1,
  pkg-config,
  # #FIXME: Could not get cmake to pick up on these dependencies
  # Omitting them prevents cmake from building the OCR video capabilities
  # Everything else should work it's just missing this one plugin
  # tesseract,
  # leptonica,
}:
let
  httplib-src = fetchFromGitHub {
    owner = "yhirose";
    repo = "cpp-httplib";
    tag = "v0.13.3";
    hash = "sha256-ESaH0+n7ycpOKM+Mnv/UgT16UEx86eFMQDHB3RVmgBw=";
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "advanced-scene-switcher";
  version = "1.37.2";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "WarmUpTill";
    repo = "SceneSwitcher";
    tag = finalAttrs.version;
    hash = "sha256-7WEQOFTuaf9TgAzArQ226AZFfVexodn+wmOF7UwvBoU=";
  };

  nativeBuildInputs = [
    cmake
    ninja
    pkg-config
  ]
  ++ lib.optionals opencv.cudaSupport [ cudaPackages.cuda_nvcc ];

  buildInputs = [
    alsa-lib
    asio
    curl
    libremidi
    nlohmann_json
    obs-studio
    opencv
    # tesseract
    # leptonica
    procps
    qt6.qtbase
    websocketpp
    libxscrnsaver
    libusb1
  ]
  ++ lib.optionals opencv.cudaSupport [ cudaPackages.cuda_cudart ];

  dontWrapQtApps = true;

  postUnpack = ''
    cp -r ${httplib-src}/* $sourceRoot/deps/cpp-httplib
    cp -r ${libremidi.src}/* $sourceRoot/deps/libremidi
    chmod -R +w $sourceRoot/deps/cpp-httplib
    chmod -R +w $sourceRoot/deps/libremidi
  '';

  # PipeWire support currently disabled in libremidi dependency.
  # see https://github.com/NixOS/nixpkgs/pull/374469
  cmakeFlags = [ (lib.cmakeBool "LIBREMIDI_NO_PIPEWIRE" true) ];

  env.NIX_CFLAGS_COMPILE = "-Wno-error=stringop-overflow -Wno-error=deprecated-declarations";

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Automated scene switcher for OBS Studio";
    homepage = "https://github.com/WarmUpTill/SceneSwitcher";
    license = lib.licenses.gpl2Plus;
    maintainers = with lib.maintainers; [
      patrickdag
      mistyttm
    ];
    inherit (obs-studio.meta) platforms;
  };
})
