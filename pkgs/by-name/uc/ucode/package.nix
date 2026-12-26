{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  pkg-config,
  json_c,
  fetchpatch,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "ucode";
  version = "0.0.20250529";

  src = fetchFromGitHub {
    owner = "ucode-lang";
    repo = "ucode";
    rev = "v${finalAttrs.version}";
    hash = "sha256-V8WGd4rSuCtGIA5oTfnagp0Dmh5FNG87/MJSeILtbM4=";
  };

  patches = [
    (fetchpatch {
      url = "https://github.com/ucode-lang/ucode/commit/4d81e6c13506599261208786cfe4ee068f346dcd.patch";
      hash = "sha256-RZhD422ue00bqam4n7jAynPDJdOzOFJnf34YbT2wH/s=";
    })
    (fetchpatch {
      url = "https://github.com/ucode-lang/ucode/commit/a7ead3169ebf355e66b399aca1dd3a5ce29e1e5b.patch";
      hash = "sha256-sc+jSAlix1jE9Cb4MMuqI7VHG6h+zpCL7UZ84awOL6M=";
    })
    # fix build w/ glibc-2.44
    (fetchpatch {
      url = "https://github.com/ucode-lang/ucode/commit/beafcff845fcdbb46308ee54422661e80300079d.patch";
      hash = "sha256-JcBk8kJHDlHLRuVR2fmsSfWqVmbFZMPF16+nPp6QFf4=";
    })
    # fix missing __u128 on aarch64-linux
    (fetchpatch {
      url = "https://github.com/ucode-lang/ucode/commit/e9972df30d142b2d8330f1ccb47e96e9e43bddcc.patch";
      hash = "sha256-pbwosPLNNVSn+aqiCZhZEhEdMxF+bip5rIoZ7sVnB2k=";
    })
  ];

  buildInputs = [
    json_c
  ];

  nativeBuildInputs = [
    cmake
    pkg-config
  ];

  meta = {
    description = "JavaScript-like language with optional templating";
    homepage = "https://github.com/ucode-lang/ucode";
    license = lib.licenses.isc;
    platforms = lib.platforms.unix;
    maintainers = with lib.maintainers; [ mkg20001 ];
    # last successful hydra build on darwin was in 2025
    broken = stdenv.hostPlatform.isDarwin;
  };
})
