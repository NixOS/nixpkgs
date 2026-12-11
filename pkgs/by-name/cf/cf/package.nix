{
  lib,
  stdenv,
  fetchFromGitHub,
  callPackage,
  fetchPnpmDeps,
  pnpmConfigHook,
  pnpm_12,
  nodejs,
  makeBinaryWrapper,
  installShellFiles,
  jq,
  moreutils,
  autoPatchelfHook,
  patchelfUnstable,
  cacert,
  nix-update-script,
  versionCheckHook,
  writableTmpDirAsHomeHook,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "cf";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1.0.0-rc.7";
=======
<<<<<<< HEAD
  version = "1.0.0-rc.7";
=======
  version = "1.1.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.1.0";
=======
  version = "1.0.0-rc.7";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "cloudflare";
    repo = "cf";
    tag = "cf@${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-jUInQ3M2I7GdndCr0NXSb/+kt4PZCKsET25OSjd6dzQ=";
=======
<<<<<<< HEAD
    hash = "sha256-jUInQ3M2I7GdndCr0NXSb/+kt4PZCKsET25OSjd6dzQ=";
=======
    hash = "sha256-jfNIYcQX8wjl95pFSoJY5glhzVMoSB6myfqDED9EnoM=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-jfNIYcQX8wjl95pFSoJY5glhzVMoSB6myfqDED9EnoM=";
=======
    hash = "sha256-jUInQ3M2I7GdndCr0NXSb/+kt4PZCKsET25OSjd6dzQ=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  pnpmWorkspaces = [ "cf" ];

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs)
      pname
      version
      src
      pnpmWorkspaces
      ;
    pnpm = pnpm_12;
    fetcherVersion = 5;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-MuqBC5x4bcJryxOGVY4yOMmeOfHV84ZvhgaHLqj6Bdk=";
=======
<<<<<<< HEAD
    hash = "sha256-MuqBC5x4bcJryxOGVY4yOMmeOfHV84ZvhgaHLqj6Bdk=";
=======
    hash = "sha256-a7XVbXtHBFxu/qfU6XIHuEVOO2j37iISoBi7RhdjN/8=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-a7XVbXtHBFxu/qfU6XIHuEVOO2j37iISoBi7RhdjN/8=";
=======
    hash = "sha256-MuqBC5x4bcJryxOGVY4yOMmeOfHV84ZvhgaHLqj6Bdk=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  nativeBuildInputs = [
    nodejs
    pnpm_12
    pnpmConfigHook
    makeBinaryWrapper
    installShellFiles
    jq
    moreutils
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    autoPatchelfHook
    # Older patchelf corrupts libvips's .init section when extending its RPATH.
    # https://github.com/NixOS/patchelf/issues/639
    patchelfUnstable
  ];

  # The npm distribution includes native workerd and sharp binaries.
  buildInputs = lib.optionals stdenv.hostPlatform.isLinux [ stdenv.cc.cc.lib ];

  env.NODE_OPTIONS = "--max-old-space-size=4096";

  buildPhase = ''
    runHook preBuild
    patchShebangs packages/cli/node_modules/.bin
    # Generated commands are committed; the build task regenerates them online.
    pnpm --filter cf exec vp pack
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p $out/bin
    pnpm config set --location=project injectWorkspacePackages true
    pnpm --filter cf --prod deploy $out/lib/cf
    # pnpm deploy writes these in a nondeterministic order. The workspace
    # file only holds build settings and is not read at runtime.
    rm $out/lib/cf/pnpm-workspace.yaml
    jq '.dependencies |= (to_entries | sort_by(.key) | from_entries)' \
      $out/lib/cf/package.json | sponge $out/lib/cf/package.json
    # Replace workerd's postinstall copy with a link to its platform package.
    for workerd in $out/lib/cf/node_modules/.pnpm/workerd@*/node_modules/workerd; do
      ln -sfr "$workerd"/../@cloudflare/workerd-*/bin/workerd "$workerd/bin/workerd"
    done
    makeWrapper ${lib.getExe nodejs} $out/bin/cf \
      --inherit-argv0 \
      --add-flags $out/lib/cf/bin/cf \
      --prefix PATH : ${lib.makeBinPath [ nodejs ]} \
      --set-default SSL_CERT_FILE ${cacert}/etc/ssl/certs/ca-bundle.crt
    ln -s cf $out/bin/cloudflare
    runHook postInstall
  '';

  preFixup = ''
    stripExclude+=("*.js" "*.mjs" "*.ts" "*.map" "*.json" "*.md")
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [
    versionCheckHook
    writableTmpDirAsHomeHook
  ];
  versionCheckKeepEnvironment = [ "HOME" ];

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    for shell in bash zsh fish; do
      CF_SEND_TELEMETRY=false DO_NOT_TRACK=1 $out/bin/cf complete "$shell" > "cf.$shell"
      # Bash's readonly globals would collide when both names are loaded.
      if [[ $shell == bash ]]; then
        sed -i 's/ShellCompDirective/__cf_ShellCompDirective/g' "cf.$shell"
      fi
      installShellCompletion --cmd cf --$shell "cf.$shell"
      # Upstream generates scripts for cf even when invoked as cloudflare.
      sed 's/cf/cloudflare/g' "cf.$shell" > "cloudflare.$shell"
      installShellCompletion --cmd cloudflare --$shell "cloudflare.$shell"
    done
  '';

  passthru.updateScript = nix-update-script {
    # Upstream currently publishes beta releases.
    extraArgs = [
      "--version=unstable"
      "--version-regex=cf@(.*)"
    ];
  };

  passthru.tests.functional = callPackage ./tests.nix {
    inherit nodejs;
    cf = finalAttrs.finalPackage;
  };

  meta = {
    description = "Command-line interface for the Cloudflare API and Workers";
    homepage = "https://developers.cloudflare.com/cf";
    changelog = "https://github.com/cloudflare/cf/blob/cf@${finalAttrs.version}/packages/cli/CHANGELOG.md";
    license = with lib.licenses; [
      mit
      asl20
    ];
    maintainers = with lib.maintainers; [
      connornelson
      philiptaron
    ];
    mainProgram = "cf";
    # The CLI is built from source; npm supplies native binaries and WASM.
    sourceProvenance = with lib.sourceTypes; [
      fromSource
      binaryNativeCode
      binaryBytecode
    ];
    # Platforms supported by both Nixpkgs and workerd's npm distribution.
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
      "aarch64-darwin"
    ];
  };
})
