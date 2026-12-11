{
  lib,
  stdenv,
<<<<<<< HEAD
<<<<<<< HEAD
  buildGoModule,
  faketty,
  fetchFromGitHub,
=======
<<<<<<< HEAD
  buildGoModule,
  faketty,
  fetchFromGitHub,
=======
  faketty,
  fetchFromGitHub,
  fetchGoModules,
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  faketty,
  fetchFromGitHub,
  fetchGoModules,
=======
  buildGoModule,
  faketty,
  fetchFromGitHub,
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  fetchPnpmDeps,
  go,
  makeWrapper,
  nodejs,
  nix-update-script,
  patchelf,
  pnpm_10,
  pnpmConfigHook,
  removeReferencesTo,
  versionCheckHook,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "cdktn-cli";
  version = "0.25.2";

  src = fetchFromGitHub {
    owner = "open-constructs";
    repo = "cdk-terrain";
    tag = "v${finalAttrs.version}";
    hash = "sha256-SAGwaC1MwMJQeulWpdODaoYFheDPwZa1k3OYK6d3pRo=";
  };

  pnpmWorkspaces = [ "cdktn-cli..." ];

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs)
      pname
      version
      src
      pnpmInstallFlags
      pnpmWorkspaces
      ;
    fetcherVersion = 3;
    hash = "sha256-VzT7a6xz/VAKkEOx6TkaO9TukO/ljPgDaqV1b2gG8L0=";
    pnpm = pnpm_10;
  };

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  hcl2json-go-modules =
    (buildGoModule {
      pname = "cdktn-hcl2json-go-modules";
      inherit (finalAttrs) version src;
      modRoot = "packages/@cdktn/hcl2json";
      vendorHash = "sha256-OiKPq0CHkOxJaFzgsaNJ02tasvHtHWylmaPRPayJob4=";
      proxyVendor = true;
      doCheck = false;
      env.GOWORK = "off";
    }).goModules;

  hcltools-go-modules =
    (buildGoModule {
      pname = "cdktn-hcltools-go-modules";
      inherit (finalAttrs) version src;
      modRoot = "packages/@cdktn/hcl-tools";
      vendorHash = "sha256-orGxkYEQVtTKvXb7/FD/CLwqSINgBQFTF5arbR0xAvE=";
      proxyVendor = true;
      doCheck = false;
      env.GOWORK = "off";
    }).goModules;
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
  hcl2json-go-modules = fetchGoModules {
    pname = "cdktn-hcl2json-go-modules";
    inherit (finalAttrs) version src;
    modRoot = "packages/@cdktn/hcl2json";
    hash = "sha256-OiKPq0CHkOxJaFzgsaNJ02tasvHtHWylmaPRPayJob4=";
    proxyVendor = true;
    env.GOWORK = "off";
  };

  hcltools-go-modules = fetchGoModules {
    pname = "cdktn-hcltools-go-modules";
    inherit (finalAttrs) version src;
    modRoot = "packages/@cdktn/hcl-tools";
    hash = "sha256-orGxkYEQVtTKvXb7/FD/CLwqSINgBQFTF5arbR0xAvE=";
    proxyVendor = true;
    env.GOWORK = "off";
  };
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  hcl2json-go-modules =
    (buildGoModule {
      pname = "cdktn-hcl2json-go-modules";
      inherit (finalAttrs) version src;
      modRoot = "packages/@cdktn/hcl2json";
      vendorHash = "sha256-OiKPq0CHkOxJaFzgsaNJ02tasvHtHWylmaPRPayJob4=";
      proxyVendor = true;
      doCheck = false;
      env.GOWORK = "off";
    }).goModules;

  hcltools-go-modules =
    (buildGoModule {
      pname = "cdktn-hcltools-go-modules";
      inherit (finalAttrs) version src;
      modRoot = "packages/@cdktn/hcl-tools";
      vendorHash = "sha256-orGxkYEQVtTKvXb7/FD/CLwqSINgBQFTF5arbR0xAvE=";
      proxyVendor = true;
      doCheck = false;
      env.GOWORK = "off";
    }).goModules;
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  pnpmInstallFlags = [ "--shamefully-hoist" ];
  strictDeps = true;
  disallowedReferences = [ go ];

  nativeBuildInputs = [
    faketty
    go
    makeWrapper
    nodejs
    patchelf
    pnpm_10
    pnpmConfigHook
    removeReferencesTo
  ];

  postPatch = ''
    patchShebangs packages
  '';

  preConfigure = ''
    export GOCACHE=$TMPDIR/go-cache
    export GOPATH=$TMPDIR/go
    export GOPROXY=file://${finalAttrs.hcltools-go-modules},file://${finalAttrs.hcl2json-go-modules}
    export GOSUMDB=off

    # Stop the build from trying to write checkpoints to /var/empty/
    export CHECKPOINT_DISABLE=1
  '';

  buildPhase = ''
    runHook preBuild

    node tools/align-version.mjs

    faketty pnpm --filter "cdktn-cli..." run build

    runHook postBuild
  '';

  doCheck = true;
  __darwinAllowLocalNetworking = true;
  checkPhase = ''
    runHook preCheck

    # The tests use this variable, rather than $HOME, so we can't use writableTmpDirAsHomeHook here
    export CDKTF_HOME=$(mktemp -d)

    # Skip tests that require terraform (unfree). At least two workers are required for the tests to work
    pnpm --filter cdktn-cli exec jest \
      --maxWorkers=$(( NIX_BUILD_CORES > 2 ? NIX_BUILD_CORES : 2 )) \
      --testPathIgnorePatterns \
       "src/test/cmds/convert.test.ts"

    runHook postCheck
  '';

  installPhase = ''
    runHook preInstall

    # pnpm prune breaks the application, so remove node_modules and reinstall prod deps from the lockfile, as recommended
    # for monorepos in the docs (https://pnpm.io/10.x/cli/prune)
    find . -name node_modules -type d -prune -exec rm -rf {} +
    pnpm install --frozen-lockfile --offline --production --ignore-scripts --shamefully-hoist --filter "cdktn-cli..."

    mkdir -p "$out/lib/cdktn"
    cp -r node_modules packages package.json "$out/lib/cdktn/"

    makeWrapper "${lib.getExe nodejs}" "$out/bin/cdktn" \
      --set-default CHECKPOINT_DISABLE 1 \
      --add-flags "--no-warnings=DEP0040" \
      --add-flags "$out/lib/cdktn/packages/cdktn-cli/bundle/bin/cdktn.js"

    runHook postInstall
  '';

  postInstall = ''
    # Go isn't needed at runtime, so remove these to decrease the closure size
    remove-references-to -t ${go} \
      "$out/lib/cdktn/packages/@cdktn/hcl-tools/main.wasm" \
      "$out/lib/cdktn/packages/@cdktn/hcl2json/main.wasm"
  '';

  nativeInstallCheckInputs = [
    versionCheckHook
  ];

  # Tries to write to /var/empty/.terraform.d on darwin
  # even with writableTmpDirAsHomeHook and CHECKPOINT_DISABLE=1
  doInstallCheck = stdenv.hostPlatform.isLinux;

  passthru.updateScript = nix-update-script {
    # Skip pre-releases
    extraArgs = [
      "--version-regex"
      "^v([\\d.]+)$"
    ];
  };

  meta = {
    description = "CDK for Terraform CLI";
    homepage = "https://cdktn.io";
    changelog = "https://github.com/open-constructs/cdk-terrain/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mpl20;
    mainProgram = "cdktn";
    maintainers = with lib.maintainers; [ deejayem ];
    platforms = lib.platforms.unix;
  };
})
