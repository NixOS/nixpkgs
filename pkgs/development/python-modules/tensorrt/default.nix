{
  lib,
  stdenv,
  cudaPackages,
  buildPythonPackage,
  pythonAtLeast,
  python,
  autoPatchelfHook,
}:
let
  inherit (cudaPackages.tensorrt)
    meta
    pname
    src
    version
    ;
  inherit (lib.versions) major minor;
  inherit (stdenv.hostPlatform) parsed;
in
buildPythonPackage {
  # Make sure to add the cudaNamePrefix tag since we're not using cudaPackages.buildRedist but this is a
  # redistributable.
  name = "${cudaPackages.cudaNamePrefix}-${pname}-${version}";
  pname =
    if cudaPackages.cudaAtLeast "13.5" then pname else "${cudaPackages.cudaNamePrefix}-${pname}";
  inherit version;

  # cudaPackages.tensorrt.src contains wheels for python 3.14 from TensorRT 11.1.
  disabled = pythonAtLeast (if lib.versionOlder version "11.1" then "3.14" else "3.15");

  src =
    let
      # https://peps.python.org/pep-0427/#file-name-convention
      distribution = pname;
      pythonTag = "cp${major python.version}${minor python.version}";
      abiTag = "none";
      platformTag = "${parsed.kernel.name}_${parsed.cpu.name}";
    in
    src + "/python/${distribution}-${version}-${pythonTag}-${abiTag}-${platformTag}.whl";

  format = "wheel";

  nativeBuildInputs = [
    autoPatchelfHook
  ];

  buildInputs = [
    cudaPackages.tensorrt
  ];

  pythonImportsCheck = [ "tensorrt" ];

  meta = {
    description = "Python bindings for TensorRT, a high-performance deep learning interface";

    # Explicitly inherit from TensorRT's meta to avoid pulling in attributes added by stdenv.mkDerivation.
    inherit (meta)
      badPlatforms
      broken
      changelog
      downloadPage
      homepage
      license
      longDescription
      maintainers
      platforms
      sourceProvenance
      teams
      ;
  };
}
