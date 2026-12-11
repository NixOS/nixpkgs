{
  lib,
<<<<<<< HEAD
<<<<<<< HEAD
  php,
=======
<<<<<<< HEAD
  php,
=======
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  php,
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  buildPecl,
  fetchFromGitHub,
  pkg-config,
  libthai,
}:

buildPecl (finalAttrs: {
  pname = "wikidiff2";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1.14.2";
=======
<<<<<<< HEAD
  version = "1.14.2";
=======
  version = "1.14.3";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.14.3";
=======
  version = "1.14.2";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "wikimedia";
    repo = "mediawiki-php-wikidiff2";
    tag = finalAttrs.version;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-rBVwqeNioLXOd6Tr2I/Jw8phL7nYsWseYwk+lZDH2tw=";
=======
<<<<<<< HEAD
    hash = "sha256-rBVwqeNioLXOd6Tr2I/Jw8phL7nYsWseYwk+lZDH2tw=";
=======
    hash = "sha256-/aZHLbTclFZ9uAzDh262nNDrivGSsA9qI1NrUGB34Qw=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-/aZHLbTclFZ9uAzDh262nNDrivGSsA9qI1NrUGB34Qw=";
=======
    hash = "sha256-rBVwqeNioLXOd6Tr2I/Jw8phL7nYsWseYwk+lZDH2tw=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  nativeBuildInputs = [ pkg-config ];
  buildInputs = [ libthai ];

  meta = {
<<<<<<< HEAD
<<<<<<< HEAD
    broken = lib.versionAtLeast php.version "8.6";
=======
<<<<<<< HEAD
    broken = lib.versionAtLeast php.version "8.6";
=======
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    broken = lib.versionAtLeast php.version "8.6";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    description = "PHP extension which formats changes between two input texts, producing HTML or JSON";
    license = lib.licenses.gpl2;
    homepage = "https://www.mediawiki.org/wiki/Wikidiff2";
    maintainers = with lib.maintainers; [ georgyo ];
  };
})
