{
  lib,
  fetchFromGitHub,
  gitMinimal,
  jq,
  nix-update-script,
  rustPlatform,
  versionCheckHook,
  stdenv,
  pkg-config,
  aws-lc,
  cacert,
  rust-jemalloc-sys,
  testers,
  darwin,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "yarn-zpm";
  version = "6.0.0-rc.25";

  src = fetchFromGitHub {
    owner = "yarnpkg";
    repo = "zpm";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ZMDwhxNA5/FDFWVrHm/YbDuZlGmQFp4bWqueoFPLja0=";
  };

  cargoHash = "sha256-56rayRCIVIB7fvzm0D/ph5JHNU3ePGP6itX59XEY9Jo=";

  cargoBuildFlags = [ "--package=zpm" ];
  cargoTestFlags = [ "--package=zpm" ];

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [
    aws-lc
    rust-jemalloc-sys
  ];

  env = {
    SSL_CERT_FILE = "${cacert}/etc/ssl/certs/ca-bundle.crt";
  };

  checkFlags = [
    "--skip=linker::helpers::tests::warns_only_when_files_were_copied"
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    "--skip=http::tests::network_concurrency_permit_is_released_after_failure"
    "--skip=http::tests::network_concurrency_limits_in_flight_response_bodies"
    "--skip=daemon::coordinator_state::taskfile_watcher::tests::notifies_when_a_source_that_did_not_exist_is_created"
    "--skip=daemon::coordinator_state::taskfile_watcher::tests::keeps_notifying_when_a_source_is_replaced"
    "--skip=daemon::coordinator_state::taskfile_watcher::tests::follows_the_sources_that_remain_after_others_are_released"
  ];

  # yarn is the Yarn Switch binary (zpm-switch package), yarn-bin is the actual package manager (zpm package)
  # See https://yarn6.netlify.app/getting-started/#:~:text=You%20can%20bypass%20Yarn%20Switch
  postInstall = ''
    mv $out/bin/yarn-bin $out/bin/yarn
    rm $out/bin/generate_daemon_types
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru = {
    updateScript = nix-update-script { };
    tests =
      let
        commonTestInputs = [
          gitMinimal
          finalAttrs.finalPackage
        ];
        commonTestSetup = ''
          export HOME=$(mktemp -d)
          git config --global user.name nixbld
          git config --global user.email nixbld@localhost
          cat > .yarnrc.yml <<EOF
          nodeLinker: node-modules
          EOF
          export YARN_ENABLE_TELEMETRY=0
        '';
      in
      {
        offline-test = testers.runCommand {
          name = "yarn-zpm-no-node-test";
          env = finalAttrs.env;
          nativeBuildInputs = commonTestInputs ++ [
            jq
          ];
          script = commonTestSetup + ''
            yarn init --no-node-version
            jq -e '.packageManager == "yarn@${finalAttrs.finalPackage.version}.local"' package.json
            jq '. + {workspaces: ["workspace-test"]}' package.json > package.json.tmp
            mv package.json.tmp package.json
            mkdir workspace-test
            jq -n '{name: "workspace-test"}' > workspace-test/package.json
            yarn install
            jq -e '.name == "workspace-test"' node_modules/workspace-test/package.json
            diff -u <(yarn workspaces list) - <<< $'.\nworkspace-test'
            touch $out
          '';
        };

        fetch-test = testers.runCommand {
          name = "yarn-zpm-fetch-test";
          hash = "sha256-2P7BT6D7HpGn4vazbHAJ9Jyc/2LcKrB4/yYzZTH97AM=";
          env = finalAttrs.env;
          nativeBuildInputs = commonTestInputs;
          script =
            commonTestSetup
            + lib.optionalString stdenv.hostPlatform.isDarwin ''
              export DYLD_INSERT_LIBRARIES=${darwin.resolvconf-shim}/lib/resolvconf-shim.dylib
            ''
            + ''
              yarn init --no-node-version
              yarn add express@5.3.0
              cp -r node_modules/express $out
            '';
        };
      };
  };

  meta = {
    description = "Yarn is an open-source package manager for JavaScript and TypeScript projects";
    homepage = "https://yarn6.netlify.app";
    changelog = "https://github.com/yarnpkg/zpm/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
    maintainers = with lib.maintainers; [ DimitarNestorov ];
    mainProgram = "yarn";
  };
})
