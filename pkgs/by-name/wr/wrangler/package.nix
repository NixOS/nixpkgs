{
  lib,
  stdenv,
  fetchFromGitHub,
  makeWrapper,
  nodejs,
  pnpm_10,
  fetchPnpmDeps,
  pnpmConfigHook,
  autoPatchelfHook,
  cacert,
  llvmPackages,
  musl,
  libx11,
  jq,
  moreutils,
  nix-update-script,
  versionCheckHook,
  writableTmpDirAsHomeHook,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "wrangler";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "4.168.0";
=======
<<<<<<< HEAD
  version = "4.168.0";
=======
  version = "4.173.1";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "4.173.1";
=======
  version = "4.168.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "cloudflare";
    repo = "workers-sdk";
    rev = "wrangler@${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-h3HJ28PebJda8L1iYyfB4y32HT5Wjq+9gWOD2Low95g=";
=======
<<<<<<< HEAD
    hash = "sha256-h3HJ28PebJda8L1iYyfB4y32HT5Wjq+9gWOD2Low95g=";
=======
    hash = "sha256-uIxwfmNHolZKMW9ThVo2LVoIBVuxBmst3RRj+5TgnHE=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-uIxwfmNHolZKMW9ThVo2LVoIBVuxBmst3RRj+5TgnHE=";
=======
    hash = "sha256-h3HJ28PebJda8L1iYyfB4y32HT5Wjq+9gWOD2Low95g=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs)
      pname
      version
      src
      postPatch
      ;
    pnpm = pnpm_10;
    fetcherVersion = 3;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-y9vVWvFR/K0LUnpDb4V3sip1LKZC7oroTeclJYAODLE=";
=======
<<<<<<< HEAD
    hash = "sha256-y9vVWvFR/K0LUnpDb4V3sip1LKZC7oroTeclJYAODLE=";
=======
    hash = "sha256-JNnD6PXNS59LfVYF/ojxjWw/tL0knqMdVbxv5It2Ods=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-JNnD6PXNS59LfVYF/ojxjWw/tL0knqMdVbxv5It2Ods=";
=======
    hash = "sha256-y9vVWvFR/K0LUnpDb4V3sip1LKZC7oroTeclJYAODLE=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };
  # pnpm packageManager version in workers-sdk root package.json may not match nixpkgs
  postPatch = ''
    jq 'del(.packageManager)' package.json | sponge package.json
    # Wrangler doesn't use kerberos
    substituteInPlace pnpm-workspace.yaml \
      --replace-fail "kerberos: true" "kerberos: false"
  '';

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--version-regex=wrangler@(.*)"
    ];
  };

  buildInputs = [
    llvmPackages.libcxx
    llvmPackages.libunwind
  ]
  ++ lib.optionals (stdenv.hostPlatform.isLinux) [
    musl # not used, but requires extra work to remove
    libx11 # for the clipboardy package
  ];

  nativeBuildInputs = [
    makeWrapper
    nodejs
    pnpmConfigHook
    pnpm_10
    jq
    moreutils
  ]
  ++ lib.optionals (stdenv.hostPlatform.isLinux) [
    autoPatchelfHook
  ];

  # Avoid V8 heap exhaustion on aarch64-darwin.
  env.NODE_OPTIONS = "--max-old-space-size=4096";

  postBuild = ''
    NODE_ENV="production" pnpm --filter wrangler... run build
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p $out/{bin,lib}
    pnpm config set --location=project injectWorkspacePackages true
    pnpm --filter=wrangler --prod deploy $out/lib
    makeWrapper ${lib.getExe nodejs} $out/bin/wrangler \
      --inherit-argv0 \
      --set "NODE_PATH" $out/lib/node_modules \
      --add-flags $out/lib/bin/wrangler.js \
      --set-default SSL_CERT_FILE "${cacert}/etc/ssl/certs/ca-bundle.crt" # https://github.com/cloudflare/workers-sdk/issues/3264
    runHook postInstall
  '';
  doInstallCheck = true;
  nativeInstallCheckInputs = [
    versionCheckHook
    writableTmpDirAsHomeHook
  ];
  versionCheckKeepEnvironment = [ "HOME" ];

  preFixup = ''
    # fixupPhase spends a lot of time trying to strip text files, which is especially slow on Darwin
    stripExclude+=("*.js" "*.ts" "*.map" "*.json" "*.md")
  '';

  meta = {
    description = "Command-line interface for all things Cloudflare Workers";
    homepage = "https://github.com/cloudflare/workers-sdk#readme";
    license = with lib.licenses; [
      mit
      asl20
    ];
    maintainers = with lib.maintainers; [
      seanrmurphy
      dezren39
      ryand56
      ezrizhu
      yuannan
    ];
    mainProgram = "wrangler";
    # Tunneling and other parts of wrangler, which require workerd won't run on
    # other systems where precompiled binaries are not provided, but most
    # commands are will still work everywhere.
    # Potential improvements: build workerd from source instead.
    inherit (nodejs.meta) platforms;
  };
})
