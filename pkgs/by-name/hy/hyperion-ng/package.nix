{
  stdenv,
  lib,
  fetchFromGitHub,
  cmake,
  gitMinimal,
  libsForQt5,
  perl,
  flatbuffers,
  protobuf,
  mbedtls,
  alsa-lib,
  hidapi,
  libcec,
  libftdi1,
  libusb1,
  libx11,
  libxcb,
  libxrandr,
  python3,
  withRPiDispmanx ? false,
  libraspberrypi,
}:

stdenv.mkDerivation rec {
  pname = "hyperion.ng";
  version = "2.1.1";

  src = fetchFromGitHub {
    owner = "hyperion-project";
    repo = "hyperion.ng";
    rev = version;
    hash = "sha256-lKLXgOrXp8DLmlpQe/33A30l4K9VX8P0q2LUA+lLYws=";
    # needed for `dependencies/external/`:
    # * rpi_ws281x` - not possible to use as a "system" lib
    # * qmdnsengine - not in nixpkgs yet
    fetchSubmodules = true;
  };

  buildInputs = [
    alsa-lib
    hidapi
    libftdi1
    libusb1
    libx11
    libxcb
    libxrandr
    flatbuffers
    protobuf
    mbedtls
    python3
    libsForQt5.qtbase
    libsForQt5.qtserialport
    libsForQt5.qtsvg
    libsForQt5.qtwebsockets
    libsForQt5.qtx11extras
  ]
  ++ lib.optional stdenv.hostPlatform.isLinux libcec
  ++ lib.optional withRPiDispmanx libraspberrypi;

  nativeBuildInputs = [
    cmake
    gitMinimal
    libsForQt5.wrapQtAppsHook
  ]
  ++ lib.optional stdenv.hostPlatform.isDarwin perl; # for macos bundle

  patchPhase = ''
    patchShebangs test/testrunner.sh
    patchShebangs src/hyperiond/CMakeLists.txt
  '';

  cmakeFlags = [
    "-DENABLE_DEPLOY_DEPENDENCIES=OFF"
    "-DUSE_SYSTEM_FLATBUFFERS_LIBS=ON"
    "-DUSE_SYSTEM_LIBFTDI_LIBS=ON"
    "-DUSE_SYSTEM_MBEDTLS_LIBS=ON"
    "-DUSE_SYSTEM_PROTO_LIBS=ON"
    # "-DUSE_SYSTEM_QMDNS_LIBS=ON"  # qmdnsengine not in nixpkgs yet
    "-DENABLE_TESTS=ON"
  ]
  ++ lib.optional (withRPiDispmanx == false) "-DENABLE_DISPMANX=OFF"
  ++ lib.optional (
    stdenv.hostPlatform.system == "aarch64-linux"
  ) "-DCMAKE_POLICY_VERSION_MINIMUM=3.5"; # required to build dependencies/external/rpi_ws281x

  doCheck = true;
  checkPhase = ''
    cd ../ && ./test/testrunner.sh && cd -
  '';

  postInstall = lib.optionalString stdenv.hostPlatform.isLinux ''
    install -Dm644 ../cmake/linux/desktop/hyperion.desktop -t $out/share/applications
    for size in 16 22 24 32 36 48 64 72 96 128 192 256 512; do
      install -Dm644 ../resources/icons/hyperion-''${size}px.png \
        $out/share/icons/hicolor/''${size}x$size/apps/hyperion.png
    done
  '';

  meta = {
    description = "Opensource Bias or Ambient Lighting implementation";
    homepage = "https://github.com/hyperion-project/hyperion.ng";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      algram
      kazenyuk
    ];
    platforms = lib.platforms.unix;
  };
}
