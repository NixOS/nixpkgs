{
  _cuda,
  addDriverRunpath,
  backendStdenv,
  buildRedist,
  cccl,
  cuda_compat,
  cuda_crt,
  cuda_nvcc,
  cudaAtLeast,
  lib,
  pkg-config,
  runCommand,
}:
let
  # Before CUDA 13 the CRT headers ship with NVCC. Copy just those headers
  # so a host compiler can use cuda_runtime_api.h without pulling in NVCC.
  crtHeaders =
    if cudaAtLeast "13.0" then
      lib.getOutput "include" cuda_crt
    else
      runCommand "${cuda_nvcc.name}-crt-headers" { meta.license = cuda_nvcc.meta.license; } ''
        mkdir -p "$out/include"
        cp -r ${cuda_nvcc}/include/crt "$out/include/"
        cp ${cuda_nvcc}/LICENSE "$out/"
      '';
in
buildRedist (finalAttrs: {
  redistName = "cuda";
  pname = "cuda_cudart";

  # NOTE: A number of packages expect cuda_cudart to be in a single directory. We restrict the package to a single
  # output to avoid breaking these assumptions. As an example, CMake expects the static libraries to exist alongside
  # the dynamic libraries.
  outputs = [
    "out"
  ];

  # We have stubs but we don't have an explicit stubs output.
  includeRemoveStubsFromRunpathHook = true;

  propagatedBuildOutputs =
    # required by CMake
    lib.optionals (lib.elem "static" finalAttrs.outputs) [ "static" ]
    # always propagate, even when cuda_compat is used, to avoid symbol linking errors
    ++ lib.optionals (lib.elem "stubs" finalAttrs.outputs) [ "stubs" ];

  # When cuda_compat is available, propagate it.
  # NOTE: `cuda_compat` can be disabled by setting the package to `null`. This is useful in cases where
  # the host OS has a recent enough CUDA driver that the compatibility library isn't needed.
  propagatedBuildInputs = [
    crtHeaders
    (lib.getOutput "include" cccl) # nv/target
  ]
  ++ lib.optionals (cuda_compat.meta.available or false) [ cuda_compat ];

  allowFHSReferences = false;

  # Patch the `cudart` package config files so they reference lib
  postPatch = ''
    local path=""
    while IFS= read -r -d $'\0' path; do
      nixLog "patching $path"
      sed -i \
        -e "s|^cudaroot\s*=.*\$||" \
        -e "s|^Libs\s*:\(.*\)\$|Libs: \1 -Wl,-rpath,${addDriverRunpath.driverLink}/lib|" \
        "$path"
    done < <(find -iname 'cudart-*.pc' -print0)
    unset -v path
  ''
  # Patch the `cuda` package config files so they reference stubs
  # NOTE: Before CUDA 13.4, libdir pointed at lib and Libs used -L${libdir}, though libcuda.so is only in lib/stubs.
  # CUDA 13.4 changed Libs to -L${libdir}/stubs. Since libdir is set to the stubs directory here, drop the extra /stubs.
  # TODO: Will this always pull in the stubs output and cause its setup hook to be executed?
  + ''
    local path=""
    while IFS= read -r -d $'\0' path; do
      nixLog "patching $path"
      sed -i \
        -e "s|^cudaroot\s*=.*\$||" \
        -e "s|^libdir\s*=.*/lib\$|libdir=''${!outputStubs:?}/lib/stubs|" \
        -e "s|-L\''${libdir}/stubs\b|-L\''${libdir}|" \
        -e "s|^Libs\s*:\(.*\)\$|Libs: \1 -Wl,-rpath,${addDriverRunpath.driverLink}/lib|" \
        "$path"
    done < <(find -iname 'cuda-*.pc' -print0)
    unset -v path
  '';

  # Namelink may not be enough, add a soname.
  # Cf. https://gitlab.kitware.com/cmake/cmake/-/issues/25536
  # NOTE: Relative symlinks is fine since this is all within the same output.
  postInstall = ''
    pushd "''${!outputStubs:?}/lib/stubs" >/dev/null
    if [[ -f libcuda.so && ! -f libcuda.so.1 ]]; then
      nixLog "creating versioned symlink for libcuda.so stub"
      ln -srv libcuda.so libcuda.so.1
    fi
    popd >/dev/null
  '';

  # Link through the installed package config files, which fails if their library paths are wrong.
  nativeInstallCheckInputs = [ pkg-config ];
  postInstallCheck = ''
    export PKG_CONFIG_PATH="$out/share/pkgconfig"
    echo 'int main(void) { return 0; }' | $CC -x c - -o /dev/null $(pkg-config --libs cuda cudart)
  '';

  # "Never again", cf. https://github.com/NixOS/nixpkgs/pull/457424
  disallowedRequisites = [ (lib.getBin cuda_nvcc) ];

  passthru.tests.host-headers = backendStdenv.mkDerivation {
    name = "${finalAttrs.finalPackage.name}-host-headers";
    __structuredAttrs = true;
    strictDeps = true;
    buildInputs = [ finalAttrs.finalPackage ];
    buildCommand = ''
      echo '#include <cuda_runtime_api.h>' | $CXX -x c++ -fsyntax-only -
      touch "$out"
    '';
  };

  meta = {
    description = "CUDA Runtime";
    pkgConfigModules = [
      "cuda"
      "cudart"
    ];
  };
})
