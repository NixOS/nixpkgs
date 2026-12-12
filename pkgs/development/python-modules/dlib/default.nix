{
  lib,
  buildPythonPackage,
  cmake,
  dlib,
  pytestCheckHook,
  setuptools,
}:

buildPythonPackage.override { inherit (dlib) stdenv; } {
  inherit (dlib)
    pname
    version
    src
    nativeBuildInputs
    buildInputs
    passthru
    meta
    ;

  patches = [ ./build-cores.patch ];

  pyproject = true;
  build-system = [
    cmake
    setuptools
  ];

  # setup.py only forwards DLIB_* environment variables to CMake and rejects
  # its own --set option, so make it read the flags from CMAKE_ARGS
  postPatch = ''
    substituteInPlace setup.py \
      --replace-fail \
        "cmake_args += cmake_extra_options" \
        "cmake_args += cmake_extra_options + os.environ.get('CMAKE_ARGS', ' ').split()"
  '';

  env.CMAKE_ARGS = toString dlib.cmakeFlags;

  dontUseCmakeConfigure = true;

  nativeCheckInputs = [
    pytestCheckHook
  ];

  doCheck =
    !(
      # The tests attempt to use CUDA on the build platform.
      # https://github.com/NixOS/nixpkgs/issues/225912
      dlib.cudaSupport

      # although AVX can be enabled, we never test with it. Some Hydra machines
      # fail because of this, however their build results are probably used on hardware
      # with AVX support.
      || dlib.avxSupport
    );
}
