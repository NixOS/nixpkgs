{
  lib,
  stdenv,
  buildNpmPackage,
  fetchFromGitHub,
  perl,
  xcbuild,
  writableTmpDirAsHomeHook,
  versionCheckHook,
  nixosTests,
  nix-update-script,
}:

buildNpmPackage (finalAttrs: {
  pname = "bitwarden-cli";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "2026.11.1";
=======
<<<<<<< HEAD
  version = "2026.11.1";
=======
  version = "2026.11.2";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "2026.11.2";
=======
  version = "2026.11.1";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "bitwarden";
    repo = "clients";
    tag = "cli-v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-i9XycoeIhmko7/gxzMkwkWBBDU1ySHg45wWE+xfz6xo=";
=======
<<<<<<< HEAD
    hash = "sha256-i9XycoeIhmko7/gxzMkwkWBBDU1ySHg45wWE+xfz6xo=";
=======
    hash = "sha256-V3CtHi1wBHl8fpe4rgfDRT+6zFBYWn8JdWni981a4oM=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-V3CtHi1wBHl8fpe4rgfDRT+6zFBYWn8JdWni981a4oM=";
=======
    hash = "sha256-i9XycoeIhmko7/gxzMkwkWBBDU1ySHg45wWE+xfz6xo=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  postPatch = ''
    # remove code under unfree license
    rm -r bitwarden_license
  '';

  npmDepsFetcherVersion = 2;

<<<<<<< HEAD
<<<<<<< HEAD
  npmDepsHash = "sha256-6YtYj+xXo29dTo7Grsf+fZ0ozomby37gMPCOPvzDh14=";
=======
<<<<<<< HEAD
  npmDepsHash = "sha256-6YtYj+xXo29dTo7Grsf+fZ0ozomby37gMPCOPvzDh14=";
=======
  npmDepsHash = "sha256-qvSiUTn+EJPmRB7ljT6NmGGzYvpbpiaufRHWUUpddOc=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  npmDepsHash = "sha256-qvSiUTn+EJPmRB7ljT6NmGGzYvpbpiaufRHWUUpddOc=";
=======
  npmDepsHash = "sha256-6YtYj+xXo29dTo7Grsf+fZ0ozomby37gMPCOPvzDh14=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  nativeBuildInputs = lib.optionals stdenv.hostPlatform.isDarwin [
    perl
    xcbuild.xcrun
  ];

  makeCacheWritable = true;

  env = {
    ELECTRON_SKIP_BINARY_DOWNLOAD = "1";
    npm_config_build_from_source = "true";
  };

  npmBuildScript = "build:oss:prod";

  npmWorkspace = "apps/cli";

  npmFlags = [ "--legacy-peer-deps" ];

  npmRebuildFlags = [
    # we'll run npm rebuild manually later
    "--ignore-scripts"
  ];

  # The default `npm prune`` is scoped to npmWorkspace and leaves root devDependencies behind.
  # Prune from the repository root before installing node_modules.
  # Note, this is an issue with npm 11+, see https://github.com/npm/cli/issues/8277
  dontNpmPrune = true;

  postConfigure = ''
    # we want to build everything from source
    shopt -s globstar
    rm -r node_modules/**/prebuilds
    shopt -u globstar

    npm rebuild --verbose
  '';

  postBuild = ''
    # remove build artifacts that bloat the closure
    shopt -s globstar
    rm -r node_modules/**/{*.target.mk,binding.Makefile,config.gypi,Makefile,Release/.deps}
    shopt -u globstar
    # Save closure size by pruning all non-production dependencies before installation
    npm prune --omit=dev --offline --ignore-scripts --legacy-peer-deps
    # Delete all JS sourcemaps, since they are unnneeded.
    find . -type f -name '*.map' -delete
  '';

  postInstall = ''
    # The @bitwarden modules are actually npm workspaces inside the source tree, which
    # leave dangling symlinks behind. They can be safely removed, because their source is
    # bundled via webpack and thus not needed at run-time.
    rm -rf $out/lib/node_modules/@bitwarden/clients/node_modules/{@bitwarden,.bin}
  ''
  + lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd bw --zsh <($out/bin/bw completion --shell zsh)
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [
    writableTmpDirAsHomeHook
    versionCheckHook
  ];
  versionCheckKeepEnvironment = [ "HOME" ];

  passthru = {
    inherit (finalAttrs) npmDeps;
    tests = {
      vaultwarden = nixosTests.vaultwarden.sqlite;
    };
    updateScript = nix-update-script {
      extraArgs = [
        "--version=stable"
        "--version-regex=^cli-v(.*)$"
      ];
    };
  };

  meta = {
    changelog = "https://github.com/bitwarden/clients/releases/tag/${finalAttrs.src.tag}";
    description = "Secure and free password manager for all of your devices";
    homepage = "https://bitwarden.com";
    license = lib.licenses.gpl3Only;
    mainProgram = "bw";
    maintainers = with lib.maintainers; [
      xiaoxiangmoe
      dotlambda
      caverav
    ];
  };
})
