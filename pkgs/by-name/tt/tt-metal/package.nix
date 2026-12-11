{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchurl,
  applyPatches,
  callPackage,
  pkg-config,
  cmake,
  ninja,
  boost,
  numactl,
  mpi,
  hwloc,
  python3,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "tt-metal";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0.80.0";
=======
<<<<<<< HEAD
  version = "0.80.0";
=======
  version = "0.83.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0.83.0";
=======
  version = "0.80.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "tenstorrent";
    repo = "tt-metal";
    tag = "v${finalAttrs.version}";
    fetchSubmodules = true;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-2TEobD5Y0K2mJ7YRlbDOcp3EgjqB5YoBJ3vxaZgoFzw=";
=======
<<<<<<< HEAD
    hash = "sha256-2TEobD5Y0K2mJ7YRlbDOcp3EgjqB5YoBJ3vxaZgoFzw=";
=======
    hash = "sha256-Gzlbi8bZ5gCjH/Ctl1XBQbR7UYpjKqpSyzPMVzYe4X4=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-Gzlbi8bZ5gCjH/Ctl1XBQbR7UYpjKqpSyzPMVzYe4X4=";
=======
    hash = "sha256-2TEobD5Y0K2mJ7YRlbDOcp3EgjqB5YoBJ3vxaZgoFzw=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  cpm = fetchurl {
    url = "https://github.com/cpm-cmake/CPM.cmake/releases/download/v0.40.2/CPM.cmake";
    hash = "sha256-yM3DLAOBZTjOInge1ylk3IZLKjSjENO3EEgSpcotg10=";
  };

  sfpi = callPackage ./sfpi.nix { };

  postUnpack = ''
    mkdir -p "$sourceRoot/runtime"
    ln -s "$sfpi" "$sourceRoot/runtime/sfpi"
  '';

  postPatch = ''
    cp $cpm cmake/CPM.cmake
    cp $cpm tt_metal/third_party/umd/cmake/CPM.cmake

    patchShebangs tt_metal/sfpi-info.sh tt_metal/llrt/hal/codegen
    substituteInPlace tt_metal/sfpi-info.sh \
      --replace-fail 'sfpi_arch=$(uname -m)' $'sfpi_dist=debian\nsfpi_arch=$(uname -m)'
  '';

  cmakeFlags = [
    (lib.cmakeBool "FETCHCONTENT_FULLY_DISCONNECTED" true)
    (lib.cmakeBool "CPM_USE_LOCAL_PACKAGES" true)
    (lib.cmakeFeature "VERSION_NUMERIC" finalAttrs.version)
    (lib.cmakeFeature "CMAKE_POLICY_VERSION_MINIMUM" "3.10")
    (lib.cmakeBool "ENABLE_TRACY" false)
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
    (lib.cmakeBool "CMAKE_COMPILE_WARNING_AS_ERROR" false)
    (lib.cmakeBool "TT_MATMUL_MODEL_FETCH" false)
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    (lib.cmakeBool "CMAKE_COMPILE_WARNING_AS_ERROR" false)
    (lib.cmakeBool "TT_MATMUL_MODEL_FETCH" false)
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  ];

  preConfigure = ''
    mkdir -p build/_deps
    ${lib.concatMapAttrsStringSep "\n"
      (name: src: "cp -r --no-preserve=ownership,mode ${src} build/_deps/${name}-src")
      (
        import ./deps.nix {
          inherit fetchFromGitHub applyPatches;
          ttMetalSrc = finalAttrs.src;
        }
      )
    }
    cp $cpm build/_deps/tt-logger-src/cmake/CPM.cmake

    appendToVar cmakeFlags "-Dcadical_SOURCE_DIR=$PWD/build/_deps/cadical-src"
    appendToVar cmakeFlags "-DCPM_umd_asio_SOURCE=$PWD/build/_deps/umd_asio-src"
    appendToVar cmakeFlags "-DCPM_ELFIO_SOURCE=$PWD/build/_deps/elfio-src"
  '';

  # CMake install fails because "$out/include/tt-logger" tree does not exist.
  preInstall = ''
    mkdir -p $out/include
    cp -r ../build/_deps/tt-logger-src/include/tt-logger $out/include/tt-logger
  '';

  enableParallelBuilding = true;

  nativeBuildInputs = [
    cmake
    ninja
    pkg-config
    python3
  ];

  buildInputs = [
    numactl
    boost
    mpi
    hwloc
  ];

  # Fixes the parallel hook crashing in the fixupPhase with no error.
  noAuditTmpdir = true;

  passthru.sfpi = finalAttrs.sfpi;

  meta = {
    description = "TT-NN operator library, and TT-Metalium low level kernel programming model";
    homepage = "https://github.com/tenstorrent/tt-metal";
    teams = [ lib.teams.tenstorrent ];
    maintainers = with lib.maintainers; [ RossComputerGuy ];
    license = lib.licenses.asl20;
    platforms = lib.platforms.linux;
  };
})
