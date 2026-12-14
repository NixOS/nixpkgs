{
  lib,
  stdenv,
  bitstring_4,
  buildPackages,
  buildPythonPackage,
  cffi,
  cmake,
  fetchFromGitHub,
  ninja,
  pyprojectVersionPatchHook,
  pytestCheckHook,
  scikit-build-core,
}:

buildPythonPackage (finalAttrs: {
  pname = "pyvex";
  # Keep angr-management, angr, archinfo, cle, and pyvex in sync.
  # nixpkgs-update: no auto update
  version = "10.0.8";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "angr";
    repo = "pyvex";
    tag = "v${finalAttrs.version}";
    hash = "sha256-uBorm371eTLDbjN+wS8+C4SNiy09q5dYLuJLUqW5+rw=";
    fetchSubmodules = true;
  };

  build-system = [
    cffi
    scikit-build-core
  ];

  dependencies = [
    # pyvex requires bitstring<5 (uses the removed ConstBitStream API)
    bitstring_4
    cffi
  ];

  depsBuildBuild = [ buildPackages.stdenv.cc ];

  nativeBuildInputs = [
    cmake
    ninja
    pyprojectVersionPatchHook
  ];

  dontUseCmakeConfigure = true;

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
    ];
  };
})
