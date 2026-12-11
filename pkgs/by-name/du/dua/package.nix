{
  stdenv,
  lib,
  rustPlatform,
  fetchFromGitHub,
  versionCheckHook,
  nix-update-script,
  installShellFiles,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "dua";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "3.1.1";
=======
<<<<<<< HEAD
  version = "3.1.1";
=======
  version = "3.2.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "3.2.0";
=======
  version = "3.1.1";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "Byron";
    repo = "dua-cli";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-g18Epj6X7t1sWsKhkvlZK0NPEFF3Ejwe2KCTdbEbEOE=";
=======
<<<<<<< HEAD
    hash = "sha256-g18Epj6X7t1sWsKhkvlZK0NPEFF3Ejwe2KCTdbEbEOE=";
=======
    hash = "sha256-6wa9wsHjpyHEJjrk5a4sHsIFqwGMk0lKE+d9JWMw2XM=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-6wa9wsHjpyHEJjrk5a4sHsIFqwGMk0lKE+d9JWMw2XM=";
=======
    hash = "sha256-g18Epj6X7t1sWsKhkvlZK0NPEFF3Ejwe2KCTdbEbEOE=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    # Remove unicode file names which leads to different checksums on HFS+
    # vs. other filesystems because of unicode normalisation.
    postFetch = ''
      rm -r $out/tests/fixtures
    '';
  };

<<<<<<< HEAD
<<<<<<< HEAD
  cargoHash = "sha256-bYFkHeATs4OaHNR5sCOKEdiV3fIKezQRcVtbc5qPC3U=";
=======
<<<<<<< HEAD
  cargoHash = "sha256-bYFkHeATs4OaHNR5sCOKEdiV3fIKezQRcVtbc5qPC3U=";
=======
  cargoHash = "sha256-X/ga/k1JL9J8pZw56c8W0DaOqj64qoULy0uEsBnWo5g=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  cargoHash = "sha256-X/ga/k1JL9J8pZw56c8W0DaOqj64qoULy0uEsBnWo5g=";
=======
  cargoHash = "sha256-bYFkHeATs4OaHNR5sCOKEdiV3fIKezQRcVtbc5qPC3U=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  checkFlags = [
    # Skip interactive tests
    "--skip=interactive::app::tests::journeys_readonly::quit_instantly_when_nothing_marked"
    "--skip=interactive::app::tests::journeys_readonly::quit_requires_two_presses_when_items_marked"
    "--skip=interactive::app::tests::journeys_readonly::once_allows_replayed_quit_to_exit stdout"
    "--skip=interactive::app::tests::journeys_readonly::simple_user_journey_read_only"
    "--skip=interactive::app::tests::journeys_with_writes::basic_user_journey_with_deletion"
    "--skip=interactive::app::tests::unit::it_can_handle_ending_traversal_reaching_top_but_skipping_levels"
    "--skip=interactive::app::tests::unit::it_can_handle_ending_traversal_without_reaching_the_top"
  ];

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  nativeBuildInputs = [ installShellFiles ];
  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    # TODO: Upstream also provides Elvish and PowerShell completions,
    # but `installShellCompletion` only has support for Bash, Zsh and Fish at the moment.
      installShellCompletion --cmd dua \
        --bash <($out/bin/dua completions bash) \
        --fish <($out/bin/dua completions fish) \
        --zsh  <($out/bin/dua completions zsh)
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Tool to conveniently learn about the disk usage of directories";
    homepage = "https://github.com/Byron/dua-cli";
    changelog = "https://github.com/Byron/dua-cli/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      killercup
      defelo
      mfrw
    ];
    mainProgram = "dua";
  };
})
