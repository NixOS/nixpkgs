{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  gitMinimal,
  fetchFromGitLab,
  glfw,
  libGL,
  glm,
  spdlog,
  cereal,
  python3Packages,
}:

let
  pin = {
    # TODO: Check the following file and ensure the dependencies are up-to-date
    # See https://github.com/google-deepmind/mujoco/blob/<VERSION>/cmake/MujocoDependencies.cmake#L17-L64
    abseil-cpp = fetchFromGitHub {
      owner = "abseil";
      repo = "abseil-cpp";
      rev = "2065f4ded0558c6f89fee67c8e5228feb4eb960e";
      hash = "sha256-CEtLO4il9/jk+bFDDV0rXeX1OkirA0u6nxrSiWq0NPM=";
    };
    benchmark = fetchFromGitHub {
      owner = "google";
      repo = "benchmark";
      rev = "9fe0854e991597a9c772e1302f76a0a3fda5e434";
      hash = "sha256-et/WC9Ncff6L3VFMuOAYqOGPgaVB+n7pSviW5Dli6tU=";
    };
    ccd = fetchFromGitHub {
      owner = "danfis";
      repo = "libccd";
      rev = "7931e764a19ef6b21b443376c699bbc9c6d4fba8";
      hash = "sha256-TIZkmqQXa0+bSWpqffIgaBela0/INNsX9LPM026x1Wk=";
    };
    eigen3 = fetchFromGitLab {
      owner = "libeigen";
      repo = "eigen";
      rev = "48f0b66cb2c41a392f88be7485205f71b97b1a16";
      hash = "sha256-S41bKTjJ9oCzpuAnyPkqfgKMpXb4H4APiVU0xhcuBZk=";
    };
    googletest = fetchFromGitHub {
      owner = "google";
      repo = "googletest";
      rev = "063de7e9578f82b369302001269680b4b1553359";
      hash = "sha256-rXsn2L0xeWvfxTjMAoWEu0UFZ7xOSfYmhbKgRF5J9co=";
    };
    miniz = fetchFromGitHub {
      owner = "richgel999";
      repo = "miniz";
      rev = "77d0dce8627735138c51770d1799a1ef48f2117d";
      hash = "sha256-/MAJWZXZ+pbelFduGE75rK/x9qEzxSFEj8RJWe3JUv0=";
    };
    qhull = fetchFromGitHub {
      owner = "qhull";
      repo = "qhull";
      rev = "d1c2fc0caa5f644f3a0f220290d4a868c68ed4f6";
      hash = "sha256-enwzl4td3lgYwQ4PXfcONKQrxChnJcvf8ehnJ6vf0yg=";
    };
    tinyobjloader = fetchFromGitHub {
      owner = "tinyobjloader";
      repo = "tinyobjloader";
      rev = "2945a967c5303b2c8c14174117c45f3302591150";
      hash = "sha256-eEgy43IzhovTjEgLz3qNsRnOkp0bcvQdWve7jOidHX4=";
    };
    tinyxml2 = fetchFromGitHub {
      owner = "leethomason";
      repo = "tinyxml2";
      rev = "e6caeae85799003f4ca74ff26ee16a789bc2af48";
      hash = "sha256-GpFFWl7/1XF1vTOxUrEo27T4Kc6oaUMvhGp9xLQfmWg=";
    };
    marchingcubecpp = fetchFromGitHub {
      owner = "aparis69";
      repo = "MarchingCubeCpp";
      rev = "f03a1b3ec29b1d7d865691ca8aea4f1eb2c2873d";
      hash = "sha256-90ei0lpJA8XuVGI0rGb3md0Qtq8/bdkU7dUCHpp88Bw=";
    };

    # cmake/third_party_deps/lodepng.cmake
    lodepng = fetchFromGitHub {
      owner = "lvandeve";
      repo = "lodepng";
      rev = "7b2893e35891c0c85bee5595caafaf3c2044b409";
      hash = "sha256-b0qPOVEwQmPh+hkRWBgKkfIREMEl1oxllfb1umGs/Aw=";
    };
  };

in
stdenv.mkDerivation (finalAttrs: {
  pname = "mujoco";
  version = "4.2.0";

  __structuredAttrs = true;
  strictDeps = true;

  # Bumping version? Make sure to look though the MuJoCo's commit
  # history for bumped dependency pins!
  src = fetchFromGitHub {
    owner = "google-deepmind";
    repo = "mujoco";
    tag = finalAttrs.version;
    hash = "sha256-UKqk+WVGHWKd3xPfvlNmcCwrlrvq5n4ipP5xPAFr3VU=";
  };

  patches = [
    ./mujoco-system-deps-dont-fetch.patch
  ];

  # Install plugins to expose them in python to fix mujoco-warp tests
  # ref. https://github.com/google-deepmind/mujoco/pull/3602
  postPatch = ''
    for plugin in actuator sensor; do
      echo "install(TARGETS $plugin)" >> plugin/$plugin/CMakeLists.txt
    done

    for plugin in sdf usd_decoder; do
      echo "install(TARGETS $plugin""_plugin)" >> plugin/$plugin/CMakeLists.txt
    done
  '';

  nativeBuildInputs = [
    cmake
    # git is needed to apply patches to ccd-src and qhull-src (see below)
    gitMinimal
  ];

  buildInputs = [
    glm

    # non-numerical
    spdlog
    cereal
    glfw
  ];

  propagatedBuildInputs = [
    # consuming MuJoCo through cmake find_package requires libGL
    libGL
  ];

  cmakeFlags = [
    (lib.cmakeBool "MUJOCO_SIMULATE_USE_SYSTEM_GLFW" true)
    (lib.cmakeBool "MUJOCO_SAMPLES_USE_SYSTEM_GLFW" true)
  ];

  # MuJoCo enables LTO. The strip hook re-indexes static libraries with a
  # ranlib that doesn't understand slim LTO objects, which makes
  # libsimulate.a unusable. Fat objects also contain regular symbols.
  env.NIX_CFLAGS_COMPILE = "-ffat-lto-objects";

  # Move things into place so that cmake doesn't try downloading dependencies.
  preConfigure = ''
    mkdir -p build/_deps
    ln -s ${pin.benchmark} build/_deps/benchmark-src
  ''
  # mujoco applies a patch on top of abseil-cpp's sources
  # https://github.com/google-deepmind/mujoco/blob/3.10.0/cmake/MujocoDependencies.cmake#L299-L300
  + ''
    cp -r ${pin.abseil-cpp} build/_deps/abseil-cpp-src
    chmod -R +w build/_deps/abseil-cpp-src
  ''
  # cccd is patched by mujoco's cmake and thus needs to be writable
  # https://github.com/google-deepmind/mujoco/blob/3.4.0/cmake/MujocoDependencies.cmake#L232-L235
  + ''
    cp -r ${pin.ccd} build/_deps/ccd-src
    chmod -R +w build/_deps/ccd-src
  ''
  + ''
    ln -s ${pin.eigen3} build/_deps/eigen3-src
    ln -s ${pin.googletest} build/_deps/googletest-src
    ln -s ${pin.miniz} build/_deps/miniz-src
  ''
  # qhull is patched by mujoco's cmake and thus needs to be writable
  # https://github.com/google-deepmind/mujoco/blob/3.4.0/cmake/MujocoDependencies.cmake#L132-L135
  + ''
    cp -r ${pin.qhull} build/_deps/qhull-src
    chmod -R +w build/_deps/qhull-src
  ''
  # lodepng needs a custom CMakeLists.txt copied into its source dir
  # by FindOrFetch, so it must be writable
  + ''
    cp -r ${pin.lodepng} build/_deps/lodepng-src
    chmod -R +w build/_deps/lodepng-src
  ''
  + ''
    ln -s ${pin.tinyobjloader} build/_deps/tinyobjloader-src
    ln -s ${pin.tinyxml2} build/_deps/tinyxml2-src
    ln -s ${pin.marchingcubecpp} build/_deps/marchingcubecpp-src
  '';

  passthru = {
    pin = {
      inherit (pin) lodepng eigen3 abseil-cpp;
    };
    tests = {
      pythonMujoco = python3Packages.mujoco;
      pythonMujocoCore = python3Packages.mujoco-core;
      pythonMujocoMjx = python3Packages.mujoco-mjx;
    };
  };

  meta = {
    description = "Multi-Joint dynamics with Contact. A general purpose physics simulator";
    homepage = "https://mujoco.org/";
    changelog = "https://mujoco.readthedocs.io/en/${finalAttrs.version}/changelog.html";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      GaetanLepage
      samuela
      tmplt
    ];
    broken = stdenv.hostPlatform.isDarwin;
  };
})
