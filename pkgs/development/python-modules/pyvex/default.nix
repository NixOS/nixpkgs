{
  lib,
  stdenv,
  bitstring_4,
  buildPackages,
  buildPythonPackage,
  cmake,
  fetchFromGitHub,
  nanobind_3,
  ninja,
  python,
  pytestCheckHook,
  scikit-build-core,
}:

buildPythonPackage (finalAttrs: {
  pname = "pyvex";
  # Keep angr-management, angr, archinfo, cle, and pyvex in sync.
  # nixpkgs-update: no auto update
  version = "10.0.10";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "angr";
    repo = "pyvex";
    tag = "v${finalAttrs.version}";
    hash = "sha256-eLtOB729MWpQtpMQptuV2FKWmotmrxG7X+9qvkeMOow=";
    fetchSubmodules = true;
  };

  build-system = [
    nanobind_3
    scikit-build-core
  ];

  dependencies = [
    # pyvex requires bitstring<5 (uses the removed ConstBitStream API)
    bitstring_4
  ];

  depsBuildBuild = [ buildPackages.stdenv.cc ];

  nativeBuildInputs = [
    cmake
    ninja
  ];

  dontUseCmakeConfigure = true;

  cmakeFlags = [
    (lib.cmakeFeature "nanobind_DIR" "${nanobind_3}/${python.sitePackages}/nanobind/cmake")
  ];

  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail 'scikit-build-core ~= 1.0.2' scikit-build-core
  ''
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    substituteInPlace vex/Makefile-gcc \
      --replace-fail '/usr/bin/ar' 'ar'
  '';

  preBuild = ''
    export CC=${stdenv.cc.targetPrefix}cc
  '';

  nativeCheckInputs = [ pytestCheckHook ];

  # Force resolving the package from $out so the compiled extension is importable.
  preCheck = ''
    rm -rf pyvex
  '';

  pythonImportsCheck = [ "pyvex" ];

  meta = {
    description = "Python interface to libVEX and VEX IR";
    homepage = "https://github.com/angr/pyvex";
    license = with lib.licenses; [
      bsd2
      gpl3Plus
      lgpl21Plus
    ];
    maintainers = with lib.maintainers; [
      connornelson
      fab
      MishowHD
    ];
  };
})
