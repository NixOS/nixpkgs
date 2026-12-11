{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  makeWrapper,
  nodejs,
  nix-update-script,
}:

buildNpmPackage (finalAttrs: {
  pname = "multi-scrobbler";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0.19.2";
=======
<<<<<<< HEAD
  version = "0.19.2";
=======
  version = "0.21.7";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0.21.7";
=======
  version = "0.19.2";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "FoxxMD";
    repo = "multi-scrobbler";
    tag = finalAttrs.version;
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-werlhhYukOhzPc5WfMeDf5fE7dPtgyxw1BIKesYUr2Q=";
  };

  npmDepsFetcherVersion = 2;
  npmDepsHash = "sha256-QkIvTLBKScxFYdvDsh6vZBPj0GH3LN4luWAqpKjKIxw=";
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-WeMfz5z6dCVLKeEyNEPFSGJyaPIMTQR1P5KhgchsenY=";
  };

  npmDepsFetcherVersion = 2;
  npmDepsHash = "sha256-uXaYRPNrZYOFPaKHr7N8ynB9RAZwc4vtd7oaLiMyVx0=";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    hash = "sha256-werlhhYukOhzPc5WfMeDf5fE7dPtgyxw1BIKesYUr2Q=";
  };

  npmDepsFetcherVersion = 2;
  npmDepsHash = "sha256-QkIvTLBKScxFYdvDsh6vZBPj0GH3LN4luWAqpKjKIxw=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  nativeBuildInputs = [ makeWrapper ];

  # A storybook devDependency refuses to install outside of pnpm, and native
  # modules aren't needed regardless.
  npmRebuildFlags = [ "--ignore-scripts" ];

  # npm's --ignore-scripts skips patch-package too.
  preBuild = ''
    node_modules/.bin/patch-package
  '';

  npmBuildScript = "build:frontend";

  postInstall = ''
    npmPkgDir="$out/lib/node_modules/${finalAttrs.pname}"

    # dist/ is gitignored; npm pack omits.
    cp -r dist "$npmPkgDir/dist"

    # node refuses type-stripping for any file under a "node_modules"
    pkgDir="$out/libexec/${finalAttrs.pname}"
    mkdir -p "$out/libexec"
    mv "$npmPkgDir" "$pkgDir"
    rmdir "$out/lib/node_modules" "$out/lib"

    mkdir -p "$out/bin"

    # node 24 runs TypeScript directly (built-in type stripping), no tsx needed.
    makeWrapper "${lib.getExe nodejs}" "$out/bin/${finalAttrs.pname}" \
      --add-flags "$pkgDir/src/backend/index.ts" \
      --set NODE_ENV production \
      --chdir "$pkgDir"
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Scrobble music from many sources to many clients";
    longDescription = ''
      multi-scrobbler monitors music listening activity from many Sources
      (Spotify, Jellyfin, Plex, Subsonic, Kodi, YouTube Music, Last.fm,
      ListenBrainz, and more) and scrobbles to many Clients (Last.fm,
      ListenBrainz, Maloja, Rocksky, teal.fm, and more).  A web interface
      on port 9078 (PORT env var) provides status, logs, and OAuth flows.
    '';
    homepage = "https://github.com/FoxxMD/multi-scrobbler";
    changelog = "https://github.com/FoxxMD/multi-scrobbler/releases/tag/${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ philocalyst ];
    mainProgram = "multi-scrobbler";
    platforms = lib.platforms.unix;
  };
})
