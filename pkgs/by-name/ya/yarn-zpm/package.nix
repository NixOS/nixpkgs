{
  lib,
  fetchFromGitHub,
  gitMinimal,
  jq,
  nix-update-script,
  runCommand,
  rustPlatform,
  versionCheckHook,
  stdenv,
  pkg-config,
  aws-lc,
  cacert,
  rust-jemalloc-sys,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "yarn-zpm";
  version = "6.0.0-rc.24";

  src = fetchFromGitHub {
    owner = "yarnpkg";
    repo = "zpm";
    tag = "v${finalAttrs.version}";
    hash = "sha256-k6Rm41y2eCUth3gwOmr2OuJ6ncbCAYxpxAObrqLK8TY=";
  };

  cargoHash = "sha256-k50inYT5gIZhq82SzScmIYztHlcfbx/Whqirp4VMXEU=";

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
    tests = {
      simple-test =
        runCommand "yarn-zpm-simple-test"
          {
            env = finalAttrs.env;
            nativeBuildInputs = [
              jq
              gitMinimal
              finalAttrs.finalPackage
            ];
          }
          ''
            export HOME=$(mktemp -d)
            git config --global user.name nixbld
            git config --global user.email nixbld@localhost
            cat > .yarnrc.yml <<EOF
            nodeLinker: node-modules
            EOF
            export YARN_ENABLE_TELEMETRY=0
            echo "26.14.0" > .node-version
            yarn init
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
  };

  meta = {
    description = "Yarn is an open-source package manager for JavaScript and TypeScript projects";
    homepage = "https://yarn6.netlify.app";
    changelog = "https://github.com/yarnpkg/zpm/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl3Plus;
    platforms = with lib.platforms; linux ++ darwin;
    maintainers = with lib.maintainers; [ DimitarNestorov ];
    mainProgram = "yarn";
  };
})
