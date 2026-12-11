{
  lib,
  stdenvNoCC,
  libsass,
  vips,
  nodejs,
  pnpm_11,
  fetchPnpmDeps,
  pnpmConfigHook,
  fetchFromGitHub,
  nixosTests,
  nix-update-script,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "lemmy-ui";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0.19.21";
=======
<<<<<<< HEAD
  version = "0.19.21";
=======
  version = "0.19.22";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0.19.22";
=======
  version = "0.19.21";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "LemmyNet";
    repo = "lemmy-ui";
    tag = finalAttrs.version;
    fetchSubmodules = true;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-2M5noLwLo6x44dfrwLkz+X3BUpSiWoXmoahGGT94yak=";
=======
<<<<<<< HEAD
    hash = "sha256-2M5noLwLo6x44dfrwLkz+X3BUpSiWoXmoahGGT94yak=";
=======
    hash = "sha256-+MbZbQT1HxTuBru2gwd+YzE91faoSMT0G11MHeRqr0E=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-+MbZbQT1HxTuBru2gwd+YzE91faoSMT0G11MHeRqr0E=";
=======
    hash = "sha256-2M5noLwLo6x44dfrwLkz+X3BUpSiWoXmoahGGT94yak=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  nativeBuildInputs = [
    nodejs
    pnpmConfigHook
    pnpm_11
  ];

  buildInputs = [
    libsass
    vips
  ];

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs) pname version src;
    pnpm = pnpm_11;
    fetcherVersion = 4;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-hCyA8hKamPKfxJ8nq7wj+teoihhsijBnLGY6KI5DCbg=";
=======
<<<<<<< HEAD
    hash = "sha256-hCyA8hKamPKfxJ8nq7wj+teoihhsijBnLGY6KI5DCbg=";
=======
    hash = "sha256-slHRaBbao+Ocr5PeTXIfonkKDPfABrke9CHJubNdE3w=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-slHRaBbao+Ocr5PeTXIfonkKDPfABrke9CHJubNdE3w=";
=======
    hash = "sha256-hCyA8hKamPKfxJ8nq7wj+teoihhsijBnLGY6KI5DCbg=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  buildPhase = ''
    runHook preBuild

    pnpm run prebuild:prod
    # Required to pass a custom value for COMMIT_HASH, as the normal
    # `pnpm build:prod` tries to derive its value by running `git`.
    # This value is only injected into the templated asset URLs for cache invalidation,
    # so we don't really need a commit hash here, just a value that changes on every
    # update.
    pnpm exec webpack --env COMMIT_HASH="${finalAttrs.version}" --mode=production

    runHook postBuild
  '';

  preInstall = ''
    mkdir $out
    cp -R ./dist $out
    cp -R ./node_modules $out
  '';

  preFixup = ''
    find $out -name libvips-cpp.so.42 -print0 | while read -d $'\0' libvips; do
      echo replacing libvips at $libvips
      rm $libvips
      ln -s ${lib.getLib vips}/lib/libvips-cpp.so.42 $libvips
    done
  '';

  passthru = {
    inherit (finalAttrs) pnpmDeps;
    updateScript = nix-update-script { };
    tests.lemmy-ui = nixosTests.lemmy;
  };

  meta = {
    description = "Web frontend for a federated link aggregator";
    homepage = "https://join-lemmy.org/";
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [
      happysalada
      billewanick
      georgyo
      lucasew
    ];
    teams = [ lib.teams.ngi ];
    inherit (nodejs.meta) platforms;
  };
})
