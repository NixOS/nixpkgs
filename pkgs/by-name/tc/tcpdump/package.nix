{
  lib,
  stdenv,
  fetchurl,
  libpcap,
  pkg-config,
  perl,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "tcpdump";
  version = "4.99.7";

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
  src = fetchurl {
    url = "https://www.tcpdump.org/release/tcpdump-${finalAttrs.version}.tar.gz";
    hash = "sha256-i+Nk4o07dF7xRZs4XNL0vA4eutel0uvfcAcdbJtbmlQ=";
  };

  postPatch = ''
    patchShebangs tests
  '';

  nativeBuildInputs = [ pkg-config ];

  nativeCheckInputs = [ perl ];

  buildInputs = [ libpcap ];

  configureFlags = lib.optional (stdenv.hostPlatform != stdenv.buildPlatform) "ac_cv_linux_vers=2";

  meta = {
    description = "Network sniffer";
    homepage = "https://www.tcpdump.org/";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ globin ];
    platforms = lib.platforms.unix;
    mainProgram = "tcpdump";
  };
})
