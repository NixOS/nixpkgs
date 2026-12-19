{
  lib,
  stdenv,
  fetchFromGitHub,
  python3,
  cmake,
  ninja,
  nix-update-script,
  testers,
  validatePkgConfig,
  # nanobind needs to run the target Python interpreter, which CMake's
  # FindPython refuses to do when cross-compiling. Request explicitly if needed.
  withPython ? stdenv.hostPlatform == stdenv.buildPlatform,
  withRust ? true,
}:

let
  pyEnv = python3.withPackages (ps: [
    ps.setuptools
    ps.tomli
    ps.pip
    ps.setuptools
  ]);
in
stdenv.mkDerivation (finalAttrs: {
  pname = "lief";
  version = "1.0.0";

  src = fetchFromGitHub {
    owner = "lief-project";
    repo = "LIEF";
    tag = finalAttrs.version;
    hash = "sha256-Qrk1k/M1fyCDpm0yyVps60mFtrN2oIEjh7REalEPGno=";
  };

  outputs = [
    "out"
    "dev"
  ]
  ++ lib.optionals withPython [
    "py"
  ];

  nativeBuildInputs = [
    cmake
    ninja
    validatePkgConfig
  ];

  # Not in propagatedBuildInputs because only the $py output needs it; $out is
  # just the library itself (e.g. C/C++ headers).
  buildInputs =
    with python3.pkgs;
    lib.optionals withPython [
      python
      build
      pathspec
      pip
      pydantic
      scikit-build-core
    ];

  cmakeFlags = [
    (lib.cmakeBool "LIEF_PYTHON_API" withPython)
    (lib.cmakeBool "LIEF_RUST_API" withRust)
    (lib.cmakeBool "LIEF_EXAMPLES" false)
    (lib.cmakeBool "BUILD_SHARED_LIBS" (!stdenv.hostPlatform.isStatic))
    (lib.cmakeFeature "Python_EXECUTABLE" pyEnv.interpreter)
  ];

  postBuild = lib.optionalString withPython ''
    pushd ../api/python
    ${pyEnv.interpreter} -m build --no-isolation --wheel --skip-dependency-check --config-setting=--parallel=$NIX_BUILD_CORES
    popd
  '';

  postInstall = lib.optionalString withPython ''
    pushd ../api/python
    ${pyEnv.interpreter} -m pip install --prefix $py dist/*.whl
    popd
  '';

  pythonImportsCheck = [ "lief" ];

  strictDeps = true;

  passthru.updateScript = nix-update-script { };

  passthru.tests = {
    pkg-config = testers.hasPkgConfigModules {
      package = finalAttrs.finalPackage;
      versionCheck = true;
    };
  };

  __structuredAttrs = true;

  meta = {
    description = "Library to Instrument Executable Formats";
    homepage = "https://lief.quarkslab.com/";
    license = lib.licenses.asl20;
    platforms = with lib.platforms; linux ++ darwin;
    maintainers = with lib.maintainers; [
      lassulus
    ];
    pkgConfigModules = [ "LIEF" ];
  };
})
