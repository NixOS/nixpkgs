{
  lib,
  stdenv,
  buildNpmPackage,
  fetchFromGitHub,
  python3,
  xcbuild,
  nix-update-script,
}:

buildNpmPackage (finalAttrs: {
  pname = "firebase-tools";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "15.37.0";
=======
<<<<<<< HEAD
  version = "15.37.0";
=======
  version = "15.39.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "15.39.0";
=======
  version = "15.37.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "firebase";
    repo = "firebase-tools";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-xwRCIqYyFEUZXCSfH4MKEKPJK5Xsulnk/REe81yz830=";
=======
<<<<<<< HEAD
    hash = "sha256-xwRCIqYyFEUZXCSfH4MKEKPJK5Xsulnk/REe81yz830=";
=======
    hash = "sha256-bk6dlDR3ggl6OZO1qfUU4RtX+DJzLegNV3mHiCB4Fz4=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-bk6dlDR3ggl6OZO1qfUU4RtX+DJzLegNV3mHiCB4Fz4=";
=======
    hash = "sha256-xwRCIqYyFEUZXCSfH4MKEKPJK5Xsulnk/REe81yz830=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  npmDepsFetcherVersion = 2;

<<<<<<< HEAD
<<<<<<< HEAD
  npmDepsHash = "sha256-uakZxFK2KAdGqpz9e8tJDY0yEHcN6maegVLBvEtpdBQ=";
=======
<<<<<<< HEAD
  npmDepsHash = "sha256-uakZxFK2KAdGqpz9e8tJDY0yEHcN6maegVLBvEtpdBQ=";
=======
  npmDepsHash = "sha256-mKoJyOTllsCKwcm/UzZ73HT9pLFGurGvoMy2x6veZ/0=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  npmDepsHash = "sha256-mKoJyOTllsCKwcm/UzZ73HT9pLFGurGvoMy2x6veZ/0=";
=======
  npmDepsHash = "sha256-uakZxFK2KAdGqpz9e8tJDY0yEHcN6maegVLBvEtpdBQ=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  # No more package-lock.json in upstream src
  postPatch = ''
    cp ./npm-shrinkwrap.json ./package-lock.json
  '';

  nativeBuildInputs = [
    python3
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    xcbuild
  ];

  env.PUPPETEER_SKIP_DOWNLOAD = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    changelog = "https://github.com/firebase/firebase-tools/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    description = "Manage, and deploy your Firebase project from the command line";
    homepage = "https://github.com/firebase/firebase-tools";
    license = lib.licenses.mit;
    mainProgram = "firebase";
    maintainers = with lib.maintainers; [
      sarahec
    ];
  };
})
