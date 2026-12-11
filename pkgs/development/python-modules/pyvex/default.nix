{
  lib,
  stdenv,
<<<<<<< HEAD
<<<<<<< HEAD
  bitstring,
=======
<<<<<<< HEAD
  bitstring,
=======
  bitstring_4,
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  bitstring_4,
=======
  bitstring,
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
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
<<<<<<< HEAD
<<<<<<< HEAD
    bitstring
=======
<<<<<<< HEAD
    bitstring
=======
    # pyvex requires bitstring<5 (uses the removed ConstBitStream API)
    bitstring_4
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    # pyvex requires bitstring<5 (uses the removed ConstBitStream API)
    bitstring_4
=======
    bitstring
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    cffi
  ];

  depsBuildBuild = [ buildPackages.stdenv.cc ];

  nativeBuildInputs = [
    cmake
    ninja
    pyprojectVersionPatchHook
  ];

  dontUseCmakeConfigure = true;

  postPatch = lib.optionalString stdenv.hostPlatform.isDarwin ''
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
