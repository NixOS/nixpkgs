{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  # crate hooks
  rustPlatform,
  stdenv,

  # dependencies
  numpy,
  meshio,

  # tests
  pytestCheckHook,
  trimesh,
}:

# The Python distribution version is the PEP 440 string "0.14.1.0", while the
# upstream release tag and the Cargo crate version are "v0.14.1"/"0.14.1".
let
  splashsurfTag = "v0.14.1";
  splashsurfSrc = fetchFromGitHub {
    owner = "InteractiveComputerGraphics";
    repo = "splashsurf";
    tag = splashsurfTag;
    hash = "sha256-jm2fTZHkQlzBUuCfdJGP/GcEM0zi4U29MpJhmzuI2J0=";
  };
in

buildPythonPackage (finalAttrs: {
  pname = "pysplashsurf";
  version = "0.14.1.0";
  pyproject = true;

  src = splashsurfSrc;

  # Use fetchCargoVendor rather than importCargoLock: the latter reads
  # ${src}/Cargo.lock at evaluation time, which nixpkgs CI rejects with
  # allow-import-from-derivation = false. fetchCargoVendor is a fixed-output
  # derivation and keeps evaluation free of IFD.
  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs) pname version src;
    hash = "sha256-Dlu+uFt2Nu0DHnFmg/CbMAKP89oT5Xsd42TuZTQLLXo=";
  };

  nativeBuildInputs = [
    rustPlatform.cargoSetupHook
    rustPlatform.maturinBuildHook
  ];

  dependencies = [ numpy ];

  optional-dependencies.meshio = [ meshio ];

  nativeCheckInputs = [
    pytestCheckHook
    meshio
    trimesh
  ];

  # test_calling.py shells out to the splashsurf CLI for its end-to-end
  # comparisons, and no splashsurf package exists in nixpkgs. The two
  # marching-cubes tests in that file still run; the four CLI tests do not.
  disabledTests = [
    "test_no_post_processing_f32"
    "test_no_post_processing_f64"
    "test_with_post_processing_f32"
    "test_with_post_processing_f64"
  ];

  # The Python bindings live in the pysplashsurf subdirectory and link against
  # the splashsurf crates of the same workspace. Build those first so maturin
  # reuses the compiled release artifacts instead of rebuilding them.
  preBuild = ''
    cargo build \
      --release \
      --target ${stdenv.targetPlatform.rust.rustcTargetSpec} \
      -p splashsurf_lib \
      -p splashsurf
  '';

  buildAndTestSubdir = "pysplashsurf";

  pythonImportsCheck = [ "pysplashsurf" ];

  meta = {
    description = "Python bindings for the splashsurf SPH surface reconstruction library";
    homepage = "https://github.com/InteractiveComputerGraphics/splashsurf";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.fluffy-den ];
    mainProgram = "pysplashsurf";
  };
})
