{
  lib,
  stdenv,
  buildPythonPackage,
  emerge,
  pytestCheckHook,
  scikit-umfpack,
  writableTmpDirAsHomeHook,
  writeShellScriptBin,
}:

buildPythonPackage {
  pname = "emerge-tests";
  inherit (emerge) version src;
  pyproject = false;

  dontBuild = true;
  dontInstall = true;

  nativeCheckInputs = [
    emerge
    pytestCheckHook
    scikit-umfpack
    writableTmpDirAsHomeHook
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    # pyvista runs `pgrep -qx Finder` on Darwin to detect headless/GUI sessions
    (writeShellScriptBin "pgrep" "exit 1")
  ];

  disabledTests = [
    # requires unfree `mkl`
    "test_pardiso_non_symmetric_csc"
    # AASDS parallel frequency sweep consumes >10 GB RAM, exceeding runner memory
    "test_wg1"
    "test_wg2"
  ];

  # Cocoa VTK requires WindowServer / GPU access for OpenGL context creation
  __noChroot = stdenv.hostPlatform.isDarwin;
}
