{
  lib,
  stdenv,
  buildPythonPackage,
  fetchPypi,
  python,
  cudaPackages,

  # nativeBuildInputs
  autoAddDriverRunpath,
  autoPatchelfHook,
  unzip,

  # dependencies
  cuda-bindings,
  packaging,
  typing-extensions,
}:

let
  version = "4.9.0";

  inherit (stdenv.hostPlatform) system;

  platform =
    {
      x86_64-linux = "manylinux_2_28_x86_64";
      aarch64-linux = "manylinux_2_28_aarch64";
    }
    .${system} or (throw "nvidia-cutlass-dsl-libs-base is not supported on ${system}");

  pyShortVersion = "cp${builtins.replaceStrings [ "." ] [ "" ] python.pythonVersion}";

  abi = pyShortVersion + lib.optionalString python.isFreeThreaded "t";

  # Which CUDA toolkit flavor of the `_cutlass_ir` extension module to ship.
  ctk = "cu${cudaPackages.cudaMajorVersion}";

  hashes = {
    base = "sha256-8vKdt2U0uZR57LpYT9y17MSH1WgnC7HO4JyeZrx1U0E=";
    core = "sha256-eq+4u3H+kYGi6GQ0QKz472mSPpGGfE+HXYCv9UM6bso=";
    cu12 = {
      x86_64-linux = {
        cp311 = "sha256-ph5OJo1lQi2p/FyV5Ow4b50VsLHXt5wkY4j6smu+2AA=";
        cp312 = "sha256-U1+QlT02r3BLcu13JZ26k2ZMEUgHCXVobR0yqmrNi1c=";
        cp313 = "sha256-J/ME0y+0IhOs6usSDmc+fcND3+sWnMf3SJfFjzCEKGQ=";
        cp314 = "sha256-HrGQwqcgu6qyh/mRggvjb1rYrs/+WXotAQnDBTagfek=";
        cp314t = "sha256-gFqL+JpJPZbj9OPDNw7oSCRM0vKC3sbroV6NdO2uHiM=";
      };
      aarch64-linux = {
        cp311 = "sha256-0oHkqWvULdJr25XtDAiIl+7EF4GwymJCEFeRmj/CAio=";
        cp312 = "sha256-ZaCsU4mK4DOQe1gyDQtOgvLITRrnB1dBdAkKp42HNdM=";
        cp313 = "sha256-9PRzDijDH1iQX2Cif9r4NepWNRcJNbtWZc1dhaFQ/NM=";
        cp314 = "sha256-uvmCYtvECcuUx+m9lPaqfJZrL4UHkDgJePPQ6an703s=";
        cp314t = "sha256-OZ/EnFMy1/RLsW7apBYP9jb2f4f3bJvHdRcIFVn2cos=";
      };
    };
    cu13 = {
      x86_64-linux = {
        cp311 = "sha256-Orr3B5T9sijgQhbVyEwi5C6Pkg2w5H4n/SUXkZ724gE=";
        cp312 = "sha256-Xm6ni6upO90Us+F565TaemcBleUJd8eorCgsoTO9N/E=";
        cp313 = "sha256-VmmjFdgLyHhkjLjYLo7oLt5QUdmTNdv9TyeerIMK/yw=";
        cp314 = "sha256-BpP3SEeHR3Bdf99gZjX6d/aXW6qSnVlm8dRoi6yzJq8=";
        cp314t = "sha256-q5RzIM69/05P77gaeJdPfk3rCCqGc61X8LYdYy2koZ8=";
      };
      aarch64-linux = {
        cp311 = "sha256-EYy1wTu47gcuI4G9Pv+FWi3Vee6jvQR6k7SQ8L1w3b8=";
        cp312 = "sha256-Wr7zEW3Y0cesTmmd+en38xukm3VvQ139gX12bQtCiP0=";
        cp313 = "sha256-emfAoTGPgpoLjsF28jqWA+9jk9x3gQIJ7JaRG4P4IK0=";
        cp314 = "sha256-WBH9HHK3IF8NBEk/jVfaOtmMm29uTxisJGHqEUO/2Jo=";
        cp314t = "sha256-UQrm4Tmo/4tCHmlw2oJVWyKQlOLbZzM7my03YMv7mDA=";
      };
    };
  };

  fetchUniversalWheel =
    flavor:
    fetchPypi {
      pname = "nvidia_cutlass_dsl_libs_${flavor}";
      inherit version;
      format = "wheel";
      python = "py3";
      dist = "py3";
      hash = hashes.${flavor};
    };

  ctkWheel = fetchPypi {
    pname = "nvidia_cutlass_dsl_libs_${ctk}";
    inherit version platform abi;
    format = "wheel";
    dist = pyShortVersion;
    python = pyShortVersion;
    hash = hashes.${ctk}.${system}.${abi} or (throw "No ${ctk} hash specified for '${system}.${abi}'");
  };
in
buildPythonPackage {
  pname = "nvidia-cutlass-dsl-libs-base";
  inherit version;
  format = "wheel";

  src = fetchUniversalWheel "base";

  pythonRemoveDeps = [
    # just a wrapper for cudaPackages.cuda_nvdisasm
    "nvidia-cuda-nvdisasm"

    # Bundled below
    "nvidia-cutlass-dsl-libs-core"
  ];
  dependencies = [
    cuda-bindings
    packaging
    typing-extensions
  ];

  nativeBuildInputs = [
    autoAddDriverRunpath
    autoPatchelfHook
    unzip
  ];

  postInstall =
    # Merge in the remaining halves of the `cutlass` package: the pure-Python sources and the
    # CUDA-toolkit-flavored `_cutlass_ir` extension along with its runtime libraries.
    ''
      for wheel in ${fetchUniversalWheel "core"} ${ctkWheel}; do
        unzip -qq "$wheel" -d "$out/${python.sitePackages}" -x '*.dist-info/*'
      done
    ''
    # Python only processes `.pth` files in directories registered as site dirs by `site.py`, not in
    # PYTHONPATH entries.
    # In nixpkgs, `buildPythonPackage` propagates dependencies via PYTHONPATH (see python's
    # setup-hook), so any downstream consumer (e.g. flash-attn) would not see the `cutlass` module.
    # `withPackages` envs work fine because they merge everything into a real site dir.
    + ''
      ln -s nvidia_cutlass_dsl/dsl_packages/cutlass "$out/${python.sitePackages}/"
    '';

  pythonImportsCheck = [ "cutlass" ];

  # No tests in the Pypi archive
  doCheck = false;

  meta = {
    description = "Bundled MLIR/CUDA runtime libraries and Python sources for the NVIDIA CUTLASS DSL";
    homepage = "https://github.com/NVIDIA/cutlass";
    changelog = "https://github.com/NVIDIA/cutlass/blob/v${version}/CHANGELOG.md";
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    license = lib.licenses.nvidiaCutlassDsl;
    maintainers = with lib.maintainers; [ GaetanLepage ];
    platforms = lib.platforms.linux;
  };
}
