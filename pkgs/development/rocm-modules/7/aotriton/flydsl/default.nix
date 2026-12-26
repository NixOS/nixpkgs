{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  python,

  # nativeBuildInputs
  cmake,
  ninja,
  clr,
  flydsl-llvm,
  libedit,
  libxml2,

  # build-system
  setuptools,
  wheel,
  pybind11,
  nanobind,
  numpy,
}:

# FlyDSL compiler, pinned and built the way aotriton expects it.
# See https://github.com/ROCm/aotriton/blob/0.15b/third_party/flydsl-compiler.txt
# and https://github.com/ROCm/aotriton/blob/0.15b/.ci/build_flydsl_wheel.sh
buildPythonPackage (finalAttrs: {
  pname = "flydsl";
  version = "0.3.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "ROCm";
    repo = "FlyDSL";
    rev = "421935cc6f09fd9b27d5d5ae52e0960e18834bd5";
    fetchSubmodules = true;
    hash = "sha256-cnylk1crmgXD0S2ktqfSxQpM11xwwVR7kikTyXNhr8A=";
  };

  patches = [
    # From aotriton's .ci/flydsl-patch/
    ./runtime-rocm-honour-rocm-path.patch
  ];

  postPatch =
    # The `cmake` PyPI shim is only needed to drive scripts/build.sh, which we replace.
    ''
      substituteInPlace pyproject.toml \
        --replace-fail '"cmake",' ""
    ''
    # The MLIR runtime libraries are copied from the read-only LLVM store path, then patchelf'd.
    # Stub generation hardcodes /bin/bash.
    + ''
      substituteInPlace python/mlir_flydsl/CMakeLists.txt \
        --replace-fail \
          'COMMAND bash -c "patchelf' \
          'COMMAND chmod -R u+w "''${_MLIR_LIBS_DIR}" COMMAND bash -c "patchelf' \
        --replace-fail "COMMAND /bin/bash" "COMMAND bash"
    '';

  build-system = [
    setuptools
    wheel
    pybind11
    nanobind
    numpy
  ];

  nativeBuildInputs = [
    cmake
    ninja
  ];

  buildInputs = [
    clr
    # Static LLVM/MLIR: its exported targets link against these
    flydsl-llvm
    libedit
    libxml2
  ];

  dontUseCmakeConfigure = true;

  env = {
    ROCM_PATH = "${clr}";
    FLYDSL_RELEASE_TYPE = "release";
    # Do not let setup.py strip/auditwheel the wheel, or rebuild via scripts/build.sh
    FLY_BUILD_WHEEL = "0";
    FLY_REBUILD = "0";
  };

  # Mirrors scripts/build.sh
  preBuild = ''
    cmake -S . -B build-fly -G Ninja \
      -DCMAKE_BUILD_TYPE=Release \
      -DMLIR_DIR=${flydsl-llvm}/lib/cmake/mlir \
      -DPython3_EXECUTABLE=${python.interpreter} \
      -Dnanobind_DIR=${nanobind}/${python.sitePackages}/nanobind/cmake \
      -DHIP_PLATFORM=amd
    cmake --build build-fly -j$NIX_BUILD_CORES
  '';

  # Lets the rpath shrinking drop the build tree from the extension modules' runpath
  preFixup = ''
    rm -r build-fly
  '';

  dependencies = [ numpy ];

  # flydsl.compiler imports torch, which aotriton stubs out (python/flyc_bootstrap.py)
  pythonImportsCheck = [
    "flydsl"
    "flydsl._mlir.ir"
  ];

  meta = {
    description = "Python DSL and MLIR compiler for AMD GPU kernels (pinned for aotriton)";
    homepage = "https://github.com/ROCm/FlyDSL";
    license = lib.licenses.asl20;
    teams = [ lib.teams.rocm ];
    platforms = lib.platforms.linux;
  };
})
