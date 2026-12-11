{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  libblake3,
  lzmaSupport ? true,
  xz ? null,
}:

assert lzmaSupport -> xz != null;

stdenv.mkDerivation (finalAttrs: {
  pname = "xdelta";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "3.2.2";
=======
<<<<<<< HEAD
  version = "3.2.2";
=======
  version = "3.3.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "3.3.0";
=======
  version = "3.2.2";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "jmacd";
    repo = "xdelta";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-flIXs6a9vU/x4ElNhYTEaunAIltRTCeVdgU1dPRNPcQ=";
=======
<<<<<<< HEAD
    hash = "sha256-flIXs6a9vU/x4ElNhYTEaunAIltRTCeVdgU1dPRNPcQ=";
=======
    hash = "sha256-0VMkx5u0qq/uP7sCCo++KbtY39Ilv8ZCVh/JZ10ixH0=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-0VMkx5u0qq/uP7sCCo++KbtY39Ilv8ZCVh/JZ10ixH0=";
=======
    hash = "sha256-flIXs6a9vU/x4ElNhYTEaunAIltRTCeVdgU1dPRNPcQ=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  sourceRoot = "${finalAttrs.src.name}/xdelta3";

  postPatch = ''
    # the template assumes a relative CMAKE_INSTALL_LIBDIR, but nixpkgs passes an absolute one
    substituteInPlace cmake/xdelta3.pc.in \
      --replace-fail '$'{prefix}/@CMAKE_INSTALL_LIBDIR@ @CMAKE_INSTALL_FULL_LIBDIR@
  '';

  nativeBuildInputs = [ cmake ];
  buildInputs = lib.optionals lzmaSupport [ xz ];

  cmakeFlags = [
    (lib.cmakeFeature "XD3_LZMA_MODE" (if lzmaSupport then "on" else "off"))
    # upstream downloads BLAKE3 with FetchContent, which can't work in the sandbox
    (lib.cmakeFeature "FETCHCONTENT_SOURCE_DIR_BLAKE3" "${libblake3.src}")
    (lib.cmakeBool "FETCHCONTENT_FULLY_DISCONNECTED" true)
  ];

  doCheck = true;

  meta = {
    description = "Binary differential compression in VCDIFF (RFC 3284) format";
    longDescription = ''
      xdelta is a command line program for delta encoding, which generates two
      file differences. This is similar to diff and patch, but it is targeted
      for binary files and does not generate human readable output.
    '';
    homepage = "https://jmacd.github.io/xdelta/";
    changelog = "https://github.com/jmacd/xdelta/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    mainProgram = "xdelta3";
    platforms = lib.platforms.unix;
    maintainers = with lib.maintainers; [ samirbgno ];
  };
})
