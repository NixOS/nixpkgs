{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  openssl,
  tdb,
  zlib,
  flex,
  bison,
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
  gawk,
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  gawk,
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "fdm";
  version = "2.2";

  src = fetchFromGitHub {
    owner = "nicm";
    repo = "fdm";
    rev = finalAttrs.version;
    hash = "sha256-Gqpz+N1ELU5jQpPJAG9s8J9UHWOJNhkT+s7+xuQazd0=";
  };

<<<<<<< HEAD
<<<<<<< HEAD
  nativeBuildInputs = [ autoreconfHook ];
=======
<<<<<<< HEAD
<<<<<<< HEAD
  nativeBuildInputs = [ autoreconfHook ];
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    autoreconfHook
    flex
    bison
  ];
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  nativeBuildInputs = [ autoreconfHook ];
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  buildInputs = [
    openssl
    tdb
    zlib
<<<<<<< HEAD
<<<<<<< HEAD
    flex
    bison
=======
<<<<<<< HEAD
    flex
    bison
=======
    gawk # Shebang of fdm-sanitize
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    gawk # Shebang of fdm-sanitize
=======
    flex
    bison
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  ];

  postInstall = ''
    install fdm-sanitize $out/bin
    mkdir -p $out/share/doc/fdm
    install -m644 MANUAL $out/share/doc/fdm
    cp -R examples $out/share/doc/fdm
  '';

  meta = {
    description = "Mail fetching and delivery tool - should do the job of getmail and procmail";
    maintainers = with lib.maintainers; [ raskin ];
    platforms = with lib.platforms; linux ++ darwin;
    homepage = "https://github.com/nicm/fdm";
    downloadPage = "https://github.com/nicm/fdm/releases";
    license = lib.licenses.isc;
  };
})
