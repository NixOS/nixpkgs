{
  lib,
  stdenv,
  cmake,
  fetchFromGitHub,
  darwin,
  fixDarwinDylibNames,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "liquid-dsp";
  version = "1.8.4";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "jgaeddert";
    repo = "liquid-dsp";
    tag = "v${finalAttrs.version}";
    hash = "sha256-1MofiIa2GoXRZNi4G7yZAXhQPCXm9iC1VJk7jXFj+jg=";
  };

  patches = [
    ./fix-cmake-pc-paths.patch
  ];

  nativeBuildInputs = [
    cmake
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    darwin.autoSignDarwinBinariesHook
    fixDarwinDylibNames
  ];

  cmakeFlags = [
    # Prevent native cpu arch from leaking into binaries.
    (lib.cmakeBool "ENABLE_SIMD" false)
    (lib.cmakeBool "FIND_SIMD" false)
    # Some build info is included as of 1.8.1. Most of these are not a problem
    # or handled by the build sandbox but the hostname should be stripped.
    (lib.cmakeBool "ENABLE_TIMESTAMPS" false)
  ];

  doCheck = true;

  meta = {
    homepage = "https://liquidsdr.org/";
    description = "Digital signal processing library for software-defined radios";
    license = lib.licenses.mit;
    platforms = lib.platforms.unix;
    maintainers = with lib.maintainers; [ iank ];
  };
})
