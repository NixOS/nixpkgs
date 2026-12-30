{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchurl,
  bc,
  bison,
  elfutils,
  flex,
  openssl,
  perl,
  python3,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libkrunfw-msb";
  version = "5.6.1-unstable-2026-11-18";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "superradcompany";
    repo = "libkrunfw";
    rev = "f0493b6f1873ed6031bc0bb87568db0095a6d3b6";
    hash = "sha256-hCYN1My9++hpS3anb9l065+wYKXyn/i0Dyjqb2rD6Gs=";
  };

  kernelSrc = fetchurl {
    url = "mirror://kernel/linux/kernel/v6.x/linux-6.12.118.tar.gz";
    hash = "sha256-dO8ClRQj4bpL2V4r5vA0rbjEe2CcsBD8Pu895lV4gAs=";
  };

  # Stage the prefetched kernel tarball so `make` does not invoke `curl` in the sandbox.
  postUnpack = ''
    mkdir -p "$sourceRoot/tarballs"
    ln -s "${finalAttrs.kernelSrc}" "$sourceRoot/tarballs/linux-6.12.118.tar.gz"
  '';

  postPatch = ''
    patchShebangs scripts
  '';

  nativeBuildInputs = [
    bc
    bison
    elfutils
    flex
    perl
    python3
    python3.pkgs.pyelftools
  ];

  buildInputs = [
    openssl
  ];

  makeFlags = [
    "PREFIX=${placeholder "out"}"
    "LIBDIR_Linux=lib"
  ];

  # Fixes https://github.com/containers/libkrunfw/issues/55
  env = lib.optionalAttrs stdenv.targetPlatform.isAarch64 {
    NIX_CFLAGS_COMPILE = "-march=armv8-a+crypto";
  };

  enableParallelBuilding = true;

  meta = {
    description = "Guest kernel shared library for microsandbox (superradcompany libkrunfw fork)";
    homepage = "https://github.com/superradcompany/libkrunfw";
    license = with lib.licenses; [
      gpl2Only
      lgpl21Only
    ];
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
})
