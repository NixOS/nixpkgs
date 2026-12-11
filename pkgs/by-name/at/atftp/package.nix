{
  lib,
  stdenv,
  autoreconfHook,
  fetchurl,
  gcc,
  makeWrapper,
  pcre2,
  perl,
  ps,
  readline,
  tcp_wrappers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "atftp";
  version = "0.8.1";

  src = fetchurl {
    url = "mirror://sourceforge/atftp/atftp-${finalAttrs.version}.tar.gz";
    hash = "sha256-lsvb0vFmFcicnbNr6bMG3hdtmhwD3LjLd3Ylv+BovCs=";
  };

  # fix test script
  postPatch = ''
    patchShebangs .
  '';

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
  nativeBuildInputs = [
    autoreconfHook
    makeWrapper
  ];

  buildInputs = [
    gcc
    pcre2
    readline
    tcp_wrappers
  ];

  nativeCheckInputs = [
    perl
    ps
  ];

  # Expects pre-GCC5 inline semantics
  env.NIX_CFLAGS_COMPILE = "-std=gnu89";

  doCheck = true;

  meta = {
    description = "Advanced tftp tools";
    changelog = "https://sourceforge.net/p/atftp/code/ci/v${finalAttrs.version}/tree/Changelog";
    homepage = "https://sourceforge.net/projects/atftp/";
    license = lib.licenses.gpl2Plus;
    maintainers = with lib.maintainers; [ raskin ];
    platforms = lib.platforms.linux;
  };
})
