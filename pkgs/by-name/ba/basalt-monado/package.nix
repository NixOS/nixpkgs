{
  config,
  autoPatchelfHook,
  boost,
  bzip2,
  cereal,
  cmake,
  eigen,
  kdePackages,
  fetchFromGitLab,
  fmt,
  freeglut,
  glew,
  lib,
  libepoxy,
  libGL,
  lz4,
  magic-enum,
  nix-update-script,
  opencv,
  pkg-config,
  stdenv,
  onetbb,
  libx11,
  cudaPackages,
  enableCuda ? config.cudaSupport,
}:

let
  opencv' = opencv.override { enableGtk3 = true; };
in
stdenv.mkDerivation {
  pname = "basalt-monado";
  version = "0-unstable-2025-09-25";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitLab {
    domain = "gitlab.freedesktop.org";
    owner = "mateosss";
    repo = "basalt";
    rev = "5337898271f5c2ce523258e93e80fd870130be31";
    hash = "sha256-IoXZlXyOc5y9aSHBU3WCNhHi4L9xzHmbv6VMEvX2ZeE=";
    fetchSubmodules = true;
  };

  # lz4 1.11 dropped the deprecated LZ4_compress_limitedOutput from its headers
  postPatch = ''
    substituteInPlace thirdparty/ros/ros_comm/utilities/roslz4/src/lz4s.c \
      --replace-fail LZ4_compress_limitedOutput LZ4_compress_default
  '';

  nativeBuildInputs = [
    autoPatchelfHook
    cmake
    kdePackages.extra-cmake-modules
    pkg-config
  ]
  ++ lib.optionals enableCuda [
    cudaPackages.cuda_nvcc
  ];

  buildInputs = [
    boost
    bzip2
    cereal
    eigen
    fmt
    freeglut
    glew
    libepoxy
    libGL
    lz4
    magic-enum
    opencv'.cxxdev
    onetbb
    libx11
  ];

  cmakeFlags = [
    (lib.cmakeBool "BASALT_INSTANTIATIONS_DOUBLE" false)
    (lib.cmakeBool "BUILD_TESTS" false)
    (lib.cmakeFeature "EIGEN_ROOT" "${eigen}/include/eigen3")
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Fork of Basalt improved for tracking XR devices with Monado";
    homepage = "https://gitlab.freedesktop.org/mateosss/basalt";
    license = lib.licenses.bsd3;
    mainProgram = "basalt_vio";
    maintainers = [ lib.maintainers.locochoco ];
    platforms = lib.platforms.linux;
  };
}
