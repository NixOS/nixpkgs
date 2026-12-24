{
  lib,
  stdenv,
  fetchFromGitHub,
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

  src = fetchFromGitHub {
    owner = "unknownbrackets";
    repo = "maxcso";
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
    libuv
    lz4
    zlib
  ];

  makeFlags = [
    "PREFIX=${placeholder "out"}"
    "USE_EXTERNAL_LIBDEFLATE=1"
  ];

  enableParallelBuilding = true;

  passthru.updateScript = unstableGitUpdater { tagPrefix = "v"; };

  meta = {
    homepage = "https://github.com/unknownbrackets/maxcso";
    description = "Fast ISO to CSO compression program for use with PSP and PS2 emulators, which uses multiple algorithms for best compression ratio";
    maintainers = with lib.maintainers; [ david-sawatzke ];
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
    license = lib.licenses.isc;
    mainProgram = "maxcso";
  };
}
