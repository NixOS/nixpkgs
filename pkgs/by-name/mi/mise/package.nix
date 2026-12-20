{
  stdenv,
  lib,
  nix-update-script,
  rustPlatform,
  fetchFromGitHub,
  installShellFiles,
  coreutils,
  bash,
  darwin,
  direnv,
  git,
  pkg-config,
  aws-lc,
  openssl,
  zstd,
  cmake,
  cacert,
  tzdata,
  python3,
  usage,
  testers,
  runCommand,
  jq,
  writableTmpDirAsHomeHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "mise";
  version = "2026.12.14";

  src = fetchFromGitHub {
    owner = "jdx";
    repo = "mise";
    tag = "v${finalAttrs.version}";
    hash = "sha256-zBmhRDnpW9X7lkArPlDBb3zQTD6j+UNNiajjQoatVpU=";
  };

  cargoHash = "sha256-cDW2pkkfT/jGCIxgpEv+yxN3Jw5uNi+rZuAkxKRW1Ts=";

  # https://github.com/jdx/mise/issues/16409
  buildNoDefaultFeatures = stdenv.hostPlatform.isDarwin;
  buildFeatures = lib.optionals stdenv.hostPlatform.isDarwin [
    "rustls-native-roots"
    "self_update"
    "vfox/vendored-lua"
  ];

  nativeBuildInputs = [
    cmake
    installShellFiles
    pkg-config
  ];

  buildInputs = [
    aws-lc
    zstd
    openssl
  ];

  postPatch = ''
    patchShebangs --build \
      ./test/data/plugins/**/bin/* \
      ./src/fake_asdf.rs \
      ./src/cli/generate/git_pre_commit.rs \
      ./src/cli/generate/snapshots/*.snap

    substituteInPlace ./src/testing.rs \
      --replace-fail '/usr/bin/env bash' '${lib.getExe bash}'

    substituteInPlace ./crates/mise-util/src/git.rs \
      --replace-fail '"git"' '"${lib.getExe git}"'

    substituteInPlace ./crates/mise-util/src/env_diff.rs \
      --replace-fail '"bash"' '"${lib.getExe bash}"'

    substituteInPlace ./src/cli/direnv/exec.rs \
      --replace-fail '"env"' '"${lib.getExe' coreutils "env"}"' \
      --replace-fail 'cmd!("direnv"' 'cmd!("${lib.getExe direnv}"'

    # tests spawn helpers with PATH=/usr/bin:/bin, which is near-empty here
    substituteInPlace ./crates/mise-util/src/cmd/tests.rs \
      --replace-fail '.env("PATH", "/usr/bin:/bin")' '.env("PATH", "${lib.getBin coreutils}/bin:/usr/bin:/bin")'

    substituteInPlace ./crates/mise-util/src/inline_command.rs \
      --replace-fail '.env("PATH", "/usr/bin:/bin")' '.env("PATH", "${lib.getBin coreutils}/bin:/usr/bin:/bin")' \
      --replace-fail 'Command::new("/bin/sh")' 'Command::new("${lib.getExe' bash "sh"}")'

    substituteInPlace ./crates/mise-util/src/agecrypt/fixtures/age-plugin-se.py \
      --replace-fail '#!/usr/bin/env python3' '#!${lib.getExe python3}'
  ''
  # the darwin sandbox refuses /usr/bin/codesign, and sigtool only signs Mach-O
  # files, not bundles. The ad-hoc signed helper is never used at runtime
  # (MISE_NOTIFICATION_RELEASE_SIGNED=0), but its files are embedded via
  # include_bytes!, so the bundle seal must still exist.
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    substituteInPlace ./crates/mise-system/build.rs \
      --replace-fail 'Command::new("/usr/bin/codesign")' 'Command::new("${lib.getExe' darwin.sigtool "codesign"}")' \
      --replace-fail 'let signed = codesign.arg(&app).output()?;' \
        'fs::create_dir_all(contents.join("_CodeSignature"))?; fs::write(contents.join("_CodeSignature/CodeResources"), b"")?; let signed = codesign.arg(&output).output()?;'
  '';

  preCheck = lib.optionalString stdenv.hostPlatform.isDarwin ''
    substituteInPlace ./crates/mise-util/src/cmd.rs \
      --replace-fail '"/bin/ps"' '"${darwin.ps}/bin/ps"'
  '';

  nativeCheckInputs = [
    cacert
    coreutils
    # gix spawns git-upload-pack by name in file:// clone tests.
    git
    python3
    rustPlatform.bindgenHook
    writableTmpDirAsHomeHook
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    # lists_every_process_on_macos compares against `ps -A`
    darwin.ps
  ];

  env = {
    # disable warnings as errors for aws-lc-sys in checkPhase
    NIX_CFLAGS_COMPILE = "-Wno-error";
    # tera date helper tests look up timezone data via TZDIR.
    TZDIR = "${tzdata}/share/zoneinfo";
    # the other profiles' 250ms slow-timeout kills tests on loaded builders
    NEXTEST_PROFILE = "ci-shared";
  };

  # the suite assumes nextest's process-per-test model: tests move or unlink
  # the process cwd, which strands later tests in a shared `cargo test` process
  useNextest = true;

  # nextest's libtest emulation takes `--skip PATTERN`, not `--skip=`
  checkFlags = [
    # last_modified will always be different in nix
    "--skip"
    "tera::tests::test_last_modified"
    # bootstrapping node-gyp through aube requires network access
    "--skip"
    "mise_binary_services_aube_node_gyp_bootstrap_trampoline"
    # we don't care about brew tests and a lot of them fails here
    "--skip"
    "system::packages::brew::cask::tests::"
    # fetching the sigstore TUF trust root requires network access
    "--skip"
    "github::sigstore::tests::test_slsa_accepts_a_rename_github_confirms"
    "--skip"
    "github::sigstore::tests::test_slsa_accepts_provenance_of_its_release"
    "--skip"
    "github::sigstore::tests::test_slsa_refuses_a_rename_github_does_not_confirm"
    "--skip"
    "github::sigstore::tests::test_slsa_rejects_provenance_of_another_release"
    "--skip"
    "github::sigstore::tests::test_slsa_rename_cannot_be_confirmed_by_a_mirror"
    # the tests below use system binaries that the Linux sandbox does not
    # provide and the darwin sandbox refuses to exec
    # the copy probe symlinks /bin/cp
    "--skip"
    "backend::spm::tests::test_inline_install_command_uses_install_environment"
    # copy sleep from /usr/bin or /bin
    "--skip"
    "toolset::running::tests::finds_a_process_by_its_executable"
    "--skip"
    "toolset::running::tests::finds_a_process_through_a_symlinked_install_path"
    "--skip"
    "toolset::running::tests::matches_whole_path_components"
    "--skip"
    "toolset::running::tests::an_executable_linked_inside_its_version_keeps_only_its_version"
    "--skip"
    "toolset::running::tests::an_executable_started_through_a_retargeted_link_keeps_only_its_version"
    "--skip"
    "toolset::running::tests::an_identity_layout_executable_keeps_only_its_version"
    # the generated wrapper uses /usr/bin/env
    "--skip"
    "backend::gem::tests::unix_wrapper_quotes_paths_with_shell_metacharacters"
    # runs the completer with PATH=/usr/bin:/bin, which needs awk
    "--skip"
    "cli::completion::shell_name_tests::a_run_completer_does_not_evaluate_the_words_it_is_given"
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    # shell out to macOS system binaries that the darwin sandbox refuses to exec
    "--skip"
    "system::defaults::tests::test_status_missing_keys_are_unset"
    "--skip"
    "file::tests::extraction::test_extract_archive_folds_appledouble_sidecars_into_their_files"
    "--skip"
    "file::tests::extraction::test_extract_archive_folds_appledouble_sidecars_when_stripping"
    # need a running cfprefsd
    "--skip"
    "system::defaults::tests::test_dock_apps_native_round_trip"
    "--skip"
    "system::defaults::tests::test_host_scopes_are_independent"
    "--skip"
    "system::defaults::tests::test_host_uuid_names_core_foundation_byhost_files"
    "--skip"
    "system::defaults::tests::test_nested_value_round_trip"
    "--skip"
    "system::defaults::tests::test_patch_native_round_trip_and_preflight"
    "--skip"
    "system::defaults::tests::test_sandboxed_round_trip_writes_container"
    # sandbox-exec is unavailable in the sandbox
    "--skip"
    "sandbox::macos::tests::"
    "--skip"
    "cmd::tests::test_macos_sandbox_preserves_piped_stdin"
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    # fake hdiutil scripts use /bin/bash, which the Linux sandbox does not provide
    "--skip"
    "file::tests::links::un_dmg_accepts_license_and_extracts_app"
    "--skip"
    "file::tests::links::un_dmg_extracts_app_without_license"
    "--skip"
    "file::tests::links::un_dmg_detaches_image_left_attached_by_interrupted_run"
    # chmods setuid, which the sandbox refuses
    "--skip"
    "system_install::tests::archive_boundary"
    # https://github.com/NixOS/nixpkgs/pull/597104
    # The sandbox's user namespace does not preserve ownership of parent directories.
    "--skip"
    "plugins::system_plugins::tests::"
    "--skip"
    "config::config_file::typed_consent::tests::ownership_checks_each_link_on_the_way"
    "--skip"
    "config::config_file::typed_consent::tests::ownership_checks_the_directories_a_link_leads_through"
    # Requires nested Landlock sandboxes.
    "--skip"
    "sandbox::landlock::tests::test_network_only_sandbox_keeps_reparenting_an_outer_sandbox_allows"
  ];

  # every test process resets the same fixed $HOME/cwd
  dontUseCargoParallelTests = true;

  cargoTestFlags = [
    # much of the suite moved into the mise-util workspace crate
    "--package=mise"
    "--package=mise-util"
    # reaches_a_server_that_requires_tls_1_3 also needs the native-tls feature.
    "--package=mise-tls"
    "--all-features"
    "--no-fail-fast"
  ];

  # HTTP tests use mock servers that bind to localhost. Without this, darwin builds fail.
  __darwinAllowLocalNetworking = true;

  postInstall = ''
    installManPage ./man/man1/mise.1

    installShellCompletion \
      --bash ./completions/mise.bash \
      --fish ./completions/mise.fish \
      --zsh ./completions/_mise

    mkdir -p $out/lib/mise
    touch $out/lib/mise/.disable-self-update
  '';

  passthru = {
    updateScript = nix-update-script {
      extraArgs = [
        # Ignore subcrate releases (fox, aqua-registry)
        "--version-regex=^v([0-9]+\\.[0-9]+\\.[0-9]+)$"
      ];
    };
    tests = {
      version = (testers.testVersion { package = finalAttrs.finalPackage; }).overrideAttrs (old: {
        nativeBuildInputs = old.nativeBuildInputs ++ [ cacert ];
      });
      usageCompat =
        # should not crash
        runCommand "mise-usage-compatibility"
          {
            nativeBuildInputs = [
              finalAttrs.finalPackage
              usage
              jq
            ];
          }
          ''
            export HOME=$(mktemp -d)

            for shl in bash fish zsh; do
              echo "testing $shl"
              usage complete-word --shell $shl --file <(mise usage) -- mise ""
            done

            touch $out
          '';
    };
  };

  meta = {
    homepage = "https://mise.jdx.dev";
    description = "Front-end to your dev env";
    changelog = "https://github.com/jdx/mise/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      konradmalik
      Br1ght0ne
    ];
    mainProgram = "mise";
  };
})
