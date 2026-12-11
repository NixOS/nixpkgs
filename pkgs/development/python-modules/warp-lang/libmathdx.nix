{
  _cuda,
  cudaPackages,
  fetchurl,
  lib,
  stdenvNoCC,
}:

let
  cudaMajorVersion = cudaPackages.cudaMajorVersion; # only 12, 13 supported

  # NOTE: The versions used should match the versions Warp requires:
  # https://github.com/NVIDIA/warp/blob/${version}/deps/libmathdx-deps.packman.xml
  # NVIDIA no longer publishes new libmathdx releases for CUDA 12.
  # nix-hash --type sha256 --to-sri $(nix-prefetch-url "https://...")
  releases = {
    "12" = {
      version = "0.3.1";
      hashes = {
        aarch64-linux = "sha256-hm7VbDNncnPxCmUoW3RglUHPiTdFWOJDSsn7XUyd47o=";
        x86_64-linux = "sha256-soL5XwAos5iA5+dxVezQFXAJBShq/Yi9YxByiUCQ+dk=";
      };
    };
    "13" = {
      version = "0.4.2";
      hashes = {
        aarch64-linux = "sha256-C/UII06sGPMWSJjbU6aKL1oLXIwh4uitKquqhQEsvTU=";
        x86_64-linux = "sha256-BXStU/CXONXsN/WlXq46KnMy3ODt8D1tIz0q+kA7BgE=";
      };
    };
  };
  release = releases.${cudaMajorVersion} or null;
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "libmathdx";
  version = release.version or "unsupported";

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
  strictDeps = true;
  __structuredAttrs = true;

>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  strictDeps = true;
  __structuredAttrs = true;

=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  outputs = [
    "out"
    "static"
  ];

  src =
    let
      baseURL = "https://developer.nvidia.com/downloads/compute/cublasdx/redist/cublasdx";
      cudaVersion = "${cudaMajorVersion}.0";
      # Starting with 0.4.2, the archive name is lowercased and uses `_` before the CUDA version:
      # - libmathdx-Linux-x86_64-0.3.1-cuda12.0.tar.gz
      # - libmathdx-linux-x86_64-0.4.2_cuda13.0.tar.gz
      newNaming = lib.versionAtLeast finalAttrs.version "0.4.2";
      name =
        lib.concatStringsSep "-" [
          finalAttrs.pname
          (if newNaming then "linux" else "Linux")
          stdenvNoCC.hostPlatform.parsed.cpu.name
          finalAttrs.version
        ]
        + (if newNaming then "_" else "-")
        + "cuda${cudaVersion}";
    in
    lib.mapNullable (
      hash:
      fetchurl {
        inherit hash name;
        url = "${baseURL}/cuda${cudaMajorVersion}/${name}.tar.gz";
      }
    ) (release.hashes.${stdenvNoCC.hostPlatform.system} or null);

  dontUnpack = true;
  dontConfigure = true;
  dontBuild = true;

  installPhase =
    let
      extraTarFlags = toString (
        # Starting with 0.4.0, the archive wraps its content in a single top-level directory
        lib.optionals (lib.versionAtLeast finalAttrs.version "0.4.0") [
          "--strip-components=1"
        ]
      );
    in
    ''
      runHook preInstall

      mkdir -p "$out"
      tar -xzf "$src" -C "$out" ${extraTarFlags}

      mkdir -p "$static"
      moveToOutput "lib/libmathdx_static.a" "$static"

      runHook postInstall
    '';

  meta = {
    description = "Library used to integrate cuBLASDx and cuFFTDx into Warp";
    homepage = "https://developer.nvidia.com/cublasdx-downloads";
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    license = with lib.licenses; [
      # By downloading and using the software, you agree to fully
      # comply with the terms and conditions of the NVIDIA Software
      # License Agreement.
      lib.licenses.nvidiaMath_sdk_sla

      # Some of the libmathdx routines were written by or derived
      # from code written by Meta Platforms, Inc. and affiliates and
      # are subject to the BSD License.
      bsd3

      # Some of the libmathdx routines were written by or derived from
      # code written by Victor Zverovich and are subject to the following
      # license:
      mit
    ];
    platforms = [
      "aarch64-linux"
      "x86_64-linux"
    ];
    maintainers = with lib.maintainers; [ yzx9 ];
  };
})
