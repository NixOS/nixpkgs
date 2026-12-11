{
  alcobar,
  buildDunePackage,
  bytesrw,
  cmdliner,
  dune-build-info,
  fetchFromGitHub,
  fmt,
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
  git,
  jsont,
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  git,
  jsont,
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  lib,
  logs,
  markup,
  mdx,
  mtime,
  psq,
  python3,
  uri,
}:

buildDunePackage (finalAttrs: {
  pname = "cascade";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1.2.1";
=======
<<<<<<< HEAD
  version = "1.2.1";
=======
  version = "1.3.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.3.0";
=======
  version = "1.2.1";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  minimalOCamlVersion = "5.2";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "samoht";
    repo = "cascade";
    tag = finalAttrs.version;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-rjuySiVqOq6Ywrozkt2mNaWyXQkXuSynBj8ebv9TLpE=";
=======
<<<<<<< HEAD
    hash = "sha256-rjuySiVqOq6Ywrozkt2mNaWyXQkXuSynBj8ebv9TLpE=";
=======
    hash = "sha256-ue9g+XI36AY7VlBLpcheYG1WbS7hPBtdqSaN22G52R8=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-ue9g+XI36AY7VlBLpcheYG1WbS7hPBtdqSaN22G52R8=";
=======
    hash = "sha256-rjuySiVqOq6Ywrozkt2mNaWyXQkXuSynBj8ebv9TLpE=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  propagatedBuildInputs = [
    dune-build-info
    fmt
    logs
    markup
    mtime
    psq
    uri
  ];
  buildInputs = [
    cmdliner
  ];

  nativeCheckInputs = [
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
    git
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    git
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    mdx.out
    python3
  ];
  checkInputs = [
    (mdx.override { inherit logs; })
    alcobar
    bytesrw
<<<<<<< HEAD
<<<<<<< HEAD
  ];
  # Some checks fail: linking error related to bytesrw
  doCheck = false;
=======
<<<<<<< HEAD
  ];
  # Some checks fail: linking error related to bytesrw
  doCheck = false;
=======
    jsont
  ];
  doCheck = true;
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    jsont
  ];
  doCheck = true;
=======
  ];
  # Some checks fail: linking error related to bytesrw
  doCheck = false;
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  meta = {
    description = "CSS generation and manipulation library for OCaml";
    homepage = "https://github.com/samoht/cascade";
    license = lib.licenses.isc;
    maintainers = [ lib.maintainers.vog ];
  };
})
