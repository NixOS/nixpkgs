{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  ninja,
  pkg-config,
  obs-studio,
  onnxruntime,
  opencv,
  qt6,
  curl,
}:

stdenv.mkDerivation rec {
  pname = "obs-backgroundremoval";
  version = "1.4.1";

  src = fetchFromGitHub {
    owner = "occ-ai";
    repo = "obs-backgroundremoval";
    tag = version;
    hash = "sha256-ND4owZCJvJmpuyYY5svGezVvid+Pi9hgU2W8EUv597s=";
  };

  nativeBuildInputs = [
    cmake
    ninja
    pkg-config
  ];

  buildInputs = [
    obs-studio
    onnxruntime
    opencv.cxxdev
    qt6.qtbase
    curl
  ];

  dontWrapQtApps = true;

  cmakeFlags = [
    "-DUSE_SYSTEM_ONNXRUNTIME=ON"
    "-DUSE_SYSTEM_OPENCV=ON"
    "-DENABLE_FRONTEND_API=OFF"
    "-DENABLE_QT=OFF"
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    # clang-scan-deps does not find libc++'s headers.
    (lib.cmakeBool "CMAKE_CXX_SCAN_FOR_MODULES" false)
  ];

  # On macOS, the plugin installs itself as in a home directory.
  postInstall =
    if stdenv.hostPlatform.isDarwin then
      ''
        mkdir -p $out/lib/obs-plugins
        mv "$out/Library/Application Support/obs-studio/plugins/obs-backgroundremoval.plugin" $out/lib/obs-plugins/
        rm -r $out/Library
      ''
    else
      null;

  meta = {
    description = "OBS plugin to replace the background in portrait images and video";
    homepage = "https://github.com/occ-ai/obs-backgroundremoval";
    maintainers = with lib.maintainers; [
      randomizedcoder
      zahrun
    ];
    license = lib.licenses.gpl3Plus;
    inherit (obs-studio.meta) platforms;
  };
}
