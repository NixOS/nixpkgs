{
  lib,
  stdenv,
  cmake,
  fetchFromGitHub,
  darwin,
  fixDarwinDylibNames,
}:

<<<<<<< HEAD
<<<<<<< HEAD
stdenv.mkDerivation rec {
  pname = "liquid-dsp";
  version = "1.8.3";
=======
<<<<<<< HEAD
<<<<<<< HEAD
stdenv.mkDerivation rec {
  pname = "liquid-dsp";
  version = "1.8.3";
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
stdenv.mkDerivation (finalAttrs: {
  pname = "liquid-dsp";
  version = "1.8.4";

  __structuredAttrs = true;
  strictDeps = true;
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
stdenv.mkDerivation rec {
  pname = "liquid-dsp";
  version = "1.8.3";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "jgaeddert";
    repo = "liquid-dsp";
<<<<<<< HEAD
<<<<<<< HEAD
    rev = "v${version}";
    sha256 = "sha256-QRCPdngQCpC+o8fCLVoixPsZ25yI1ZEo8ePreC2S0Yk=";
=======
<<<<<<< HEAD
    rev = "v${version}";
    sha256 = "sha256-QRCPdngQCpC+o8fCLVoixPsZ25yI1ZEo8ePreC2S0Yk=";
=======
    tag = "v${finalAttrs.version}";
    hash = "sha256-1MofiIa2GoXRZNi4G7yZAXhQPCXm9iC1VJk7jXFj+jg=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    tag = "v${finalAttrs.version}";
    hash = "sha256-1MofiIa2GoXRZNi4G7yZAXhQPCXm9iC1VJk7jXFj+jg=";
=======
    rev = "v${version}";
    sha256 = "sha256-QRCPdngQCpC+o8fCLVoixPsZ25yI1ZEo8ePreC2S0Yk=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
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
<<<<<<< HEAD
<<<<<<< HEAD
}
=======
<<<<<<< HEAD
}
=======
})
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
})
=======
}
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
