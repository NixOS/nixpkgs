{
  lib,
  stdenv,
  fetchFromGitHub,
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  libuv,
  lz4,
  zlib,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "maxcso";
  version = "1.13.0";
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pkg-config,
  libdeflate,
  libuv,
  lz4,
  zlib,
  unstableGitUpdater,
}:

stdenv.mkDerivation {
  pname = "maxcso";
  version = "1.13.0-unstable-2024-01-25";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  libuv,
  lz4,
  zlib,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "maxcso";
  version = "1.13.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "unknownbrackets";
    repo = "maxcso";
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    rev = "v${finalAttrs.version}";
    sha256 = "sha256-6LjR1ZMZsi6toz9swPzNmSAlrUykwvVdYi1mR8Ctq5U=";
  };

  buildInputs = [
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
    rev = "961f232cf99d546b2b7e704c0ecf3fc5bea52221";
    hash = "sha256-j/3fGi7tU7T02V4uPK/hUmAervHBOGpfbhJXH7g5Ib0=";
  };

  # Use libdeflate from nixpkgs
  postPatch = ''
    rm -r libdeflate
  '';

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [
    libdeflate
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    rev = "v${finalAttrs.version}";
    sha256 = "sha256-6LjR1ZMZsi6toz9swPzNmSAlrUykwvVdYi1mR8Ctq5U=";
  };

  buildInputs = [
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    libuv
    lz4
    zlib
  ];

<<<<<<< HEAD
<<<<<<< HEAD
  makeFlags = [ "PREFIX=$(out)" ];
=======
<<<<<<< HEAD
<<<<<<< HEAD
  makeFlags = [ "PREFIX=$(out)" ];
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  makeFlags = [
    "PREFIX=${placeholder "out"}"
    "USE_EXTERNAL_LIBDEFLATE=1"
  ];

  enableParallelBuilding = true;

  passthru.updateScript = unstableGitUpdater { tagPrefix = "v"; };
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  makeFlags = [ "PREFIX=$(out)" ];
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  meta = {
    homepage = "https://github.com/unknownbrackets/maxcso";
    description = "Fast ISO to CSO compression program for use with PSP and PS2 emulators, which uses multiple algorithms for best compression ratio";
    maintainers = with lib.maintainers; [ david-sawatzke ];
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
    license = lib.licenses.isc;
    mainProgram = "maxcso";
  };
<<<<<<< HEAD
<<<<<<< HEAD
})
=======
<<<<<<< HEAD
})
=======
}
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
}
=======
})
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
