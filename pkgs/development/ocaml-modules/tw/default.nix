{
  buildDunePackage,
  cascade,
  cmdliner,
  fetchFromGitHub,
  fmt,
  lib,
  re,
}:

buildDunePackage (finalAttrs: {
  pname = "tw";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1.2.0";
=======
<<<<<<< HEAD
  version = "1.2.0";
=======
  version = "1.3.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.3.0";
=======
  version = "1.2.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  minimalOCamlVersion = "5.2";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "samoht";
    repo = "tw";
    tag = finalAttrs.version;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-lmEAl9XDKSAcT4qHpTTGienKcMUjqvYgrdPmXteHKAo=";
=======
<<<<<<< HEAD
    hash = "sha256-lmEAl9XDKSAcT4qHpTTGienKcMUjqvYgrdPmXteHKAo=";
=======
    hash = "sha256-76nHSGcmdk2QCb65aOWl/waCgJQ1ndMSlIOuifmI7HU=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-76nHSGcmdk2QCb65aOWl/waCgJQ1ndMSlIOuifmI7HU=";
=======
    hash = "sha256-lmEAl9XDKSAcT4qHpTTGienKcMUjqvYgrdPmXteHKAo=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  propagatedBuildInputs = [ cascade ];
  buildInputs = [
    cmdliner
    fmt
    re
  ];

  # Disabling tests because they check for byte-for-byte identical
  # output with tailwindcss, so they are tied to a specific
  # tailwindcss version, and would prevent independent upgrades of tw
  # and tailwindcss.
  doCheck = false;

  meta = {
    description = "Type-safe Tailwind CSS v4 in OCaml";
    homepage = "https://github.com/samoht/tw";
    mainProgram = "tw";
    license = lib.licenses.isc;
    maintainers = [ lib.maintainers.vog ];
  };
})
