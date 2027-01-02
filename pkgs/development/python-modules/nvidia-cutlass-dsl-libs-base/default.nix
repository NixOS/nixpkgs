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
  numpy,
  packaging,
  typing-extensions,
}:

let
  version = "4.9.1";

  inherit (stdenv.hostPlatform) system;

  platform =
    {
      x86_64-linux = "manylinux_2_28_x86_64";
      aarch64-linux = "manylinux_2_28_aarch64";
    }
    .${system} or (throw "nvidia-cutlass-dsl-libs-base is not supported on ${system}");

  pyShortVersion = "cp${builtins.replaceStrings [ "." ] [ "" ] python.pythonVersion}";
  pyAbiVersion = pyShortVersion + lib.optionalString python.isFreeThreaded "t";

  # Which CUDA toolkit flavor of the `_cutlass_ir` extension module to ship.
  ctk = "cu${cudaPackages.cudaMajorVersion}";

  hashes = {
    base = "sha256-lq24DdnvHWDJIuZFQ7B0WsM+6mshhSYo7hBLGvG50x0=";
    cu12 = {
      x86_64-linux = {
        cp311 = "sha256-2merNDtOjaW5ijmFj5P4fJcrxjWqVEcXpxooVACx3qs=";
        cp312 = "sha256-hB3ma0Aq5R5V+4bstqWwhAfRjcaru0gJB9XPWXx2cL0=";
        cp313 = "sha256-H2gs1DPP38fkA/x+FaXTsdbzrRkFV2WAbJlHautulO8=";
        cp314 = "sha256-oz9Gi+OMrxTOo7/5iijHiu01bOeYE2+SH8wK7eVJBnI=";
        cp314t = "sha256-docbJafK2Kany7gYlbEGGCU2Iy9jwCAGPJfBzpNMl+4=";
      };
      aarch64-linux = {
        cp311 = "sha256-Clp/ztMDVNGWVO8EUHdoybaM8PdIHgmC8RYafHMnLQ4=";
        cp312 = "sha256-mGXXbErf8SW6VhYZAFZNI81GjBMgHS7b4FdAlN/m4go=";
        cp313 = "sha256-oF+HqVWIGjBRuisrMEVrtIqEUyT6PnWeG0c+NVTBMfM=";
        cp314 = "sha256-gMiGoT7USpLzyFxzXsLsxh/7KPjEd0AY6Zv341dM8Xs=";
        cp314t = "sha256-5Di+SojLd2dtJbeANh1/zSqdG5ZjZfPJ+2dFnb88j2g=";
      };
    };
    cu13 = {
      x86_64-linux = {
        cp311 = "sha256-jkacyRGZoYfijAb8N8OpD2LnR5cg/KMFyVJYm3Gq5AQ=";
        cp312 = "sha256-Rke9zyqA14WMe3aPTTauga419li4LD7T91ExFmzOSSo=";
        cp313 = "sha256-3UkGo1WDSWtx7o4ILOMunBCVUAdIM3EwJIDc8visStM=";
        cp314 = "sha256-bQruwKtqu+2o6xCXoERC1ykjdr4qfoXkqapAdsoF2rk=";
        cp314t = "sha256-yDKByciny2q/u/9talEzK1JsAQKtK8hujDAHoYKBBAA=";
      };
      aarch64-linux = {
        cp311 = "sha256-1/oFfprgHrODcWqWetdyK+tiqsCC7sMIjbplO9OxCaM=";
        cp312 = "sha256-E+POM5WqzGWyfVD1aXv+Skq/SmuDSKiorGk4O4YCaLU=";
        cp313 = "sha256-F8MwDWJr43aUGMCJlZCLeIrAmFd0MgMPmeEqF9QFy5I=";
        cp314 = "sha256-0K9EGe+jQJWUcSqA0/3JSdTHSeVlr8xhCCYdPsRp2Gw=";
        cp314t = "sha256-n40rb58K4IdEoMg6wYjLhl09R7lEabk9atzyP72Sa7o=";
      };
    };
    core = "sha256-KOYHRl8O3IXnPbyss8VNL7KTn2y/y+M8wQA11rdZ9Lc=";
  };

  fetchCudaLibsWheel =
    flavor:
    fetchPypi {
      pname = "nvidia_cutlass_dsl_libs_${flavor}";
      inherit version platform;
      format = "wheel";
      dist = pyShortVersion;
      python = pyShortVersion;
      abi = pyAbiVersion;
      hash =
        hashes.${flavor}.${system}.${pyAbiVersion}
          or (throw "No ${flavor} hash specified for '${system}.${pyAbiVersion}'");
    };

  # Pure-Python `cutlass` sources. They unpack into the very same
  # `nvidia_cutlass_dsl/dsl_packages/cutlass` directory as the wheels above, so all of them have to
  # end up in a single prefix.
  coreWheel = fetchPypi {
    pname = "nvidia_cutlass_dsl_libs_core";
    inherit version;
    format = "wheel";
    python = "py3";
    dist = "py3";
    hash = hashes.core;
  };
in
buildPythonPackage {
  pname = "nvidia-cutlass-dsl-libs-base";
  inherit version;
  format = "wheel";

  src = fetchPypi {
    pname = "nvidia_cutlass_dsl_libs_base";
    inherit version;
    format = "wheel";
    python = "py3";
    dist = "py3";
    hash = hashes.base;
  };

  pythonRemoveDeps = [
    # just a wrapper for cudaPackages.cuda_nvdisasm
    "nvidia-cuda-nvdisasm"

    # Bundled below
    "nvidia-cutlass-dsl-libs-core"
  ];
  dependencies = [
    cuda-bindings
    numpy
    packaging
    typing-extensions
  ];

  nativeBuildInputs = [
    autoAddDriverRunpath
    autoPatchelfHook
    unzip
  ];

  autoPatchelfIgnoreMissingDeps = [
    # libmlir_cuda_runtime.so links libcuda.so.1
    # autoAddDriverRunpath bakes the driver path into the runpath; tell autoPatchelfHook not to fail
    # on it.
    "libcuda.so.1"
  ];

  postInstall =
    # Merge in the remaining halves of the `cutlass` package: the pure-Python sources and the
    # CUDA-toolkit-flavored `_cutlass_ir` extension along with its runtime libraries.
    ''
      for wheel in ${coreWheel} ${fetchCudaLibsWheel ctk}; do
        unzip -qq "$wheel" -d "$out/${python.sitePackages}" -x '*.dist-info/*'
      done
    ''
    # `_mlir_libs/__init__.py` locates `libcute_dsl_runtime.so` by walking up to a parent directory
    # named `nvidia_cutlass_dsl`.
    # That walk comes up empty when `cutlass` is imported through the top-level symlink created
    # below, which leaves `CUTE_DSL_LIBS` unset, so point it at the real location instead.
    + ''
      substituteInPlace "$out/${python.sitePackages}/nvidia_cutlass_dsl/dsl_packages/cutlass/_mlir/_mlir_libs/__init__.py" \
        --replace-fail \
          "    nvidia_root = None" \
          "    nvidia_root = Path(\"$out/${python.sitePackages}/nvidia_cutlass_dsl\")"
    ''
    # The wheels ship `cutlass` nested under `nvidia_cutlass_dsl/dsl_packages/`, exposed at the top
    # level via `nvidia_cutlass_dsl_packages.pth`.
    # Python only processes `.pth` files in directories registered as site dirs by `site.py`, not in
    # PYTHONPATH entries.
    # In nixpkgs, `buildPythonPackage` propagates dependencies via PYTHONPATH (see python's
    # setup-hook), so any downstream consumer (e.g. flash-attn) would not see the `cutlass` module.
    # `withPackages` envs work fine because they merge everything into a real site dir.
    # Symlinking them to the site-packages root makes them importable in both modes.
    + ''
      for pkg in "$out/${python.sitePackages}"/nvidia_cutlass_dsl/dsl_packages/*; do
        ln -s "nvidia_cutlass_dsl/dsl_packages/$(basename "$pkg")" "$out/${python.sitePackages}/"
      done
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
