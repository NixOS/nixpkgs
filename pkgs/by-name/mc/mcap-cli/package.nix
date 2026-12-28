{
  lib,
  stdenv,
  buildPackages,
  rustPlatform,
  fetchFromGitHub,
  installShellFiles,
  pkg-config,
  sqlite,
  zstd,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "mcap-cli";
  version = "0.4.0";

  src = fetchFromGitHub {
    owner = "foxglove";
    repo = "mcap";
    tag = "releases/mcap-cli/v${finalAttrs.version}";
    # The tests read .bag, .db3 and .mcap fixtures that are git-lfs objects
    fetchLFS = true;
    # build.rs embeds the commit hash that `git archive` substitutes for `$Format:%H$`.
    postCheckout = ''
      sed --in-place 's/\$Format:%H\$/'"$(git -C "$out" rev-parse HEAD)"'/' "$out/rust/cli/build.rs"
    '';
    hash = "sha256-1UM+sY24vTYTRhwivpsBj4WqoH/s+mobEWcIiU5yc1Q=";
  };

  cargoHash = "sha256-Iun3xsMWrFb/xa1NXceOej0l9ErM+LxxoJRQfRkxsCA=";

  # The repository root is a Cargo workspace of the `mcap` library and this CLI;
  # build and test only the CLI member.
  buildAndTestSubdir = "rust/cli";

  __darwinAllowLocalNetworking = true;

  nativeBuildInputs = [
    installShellFiles
    pkg-config
  ];

  buildInputs = [
    sqlite
    zstd
  ];

  # Completions come out of the built binary, so a cross build needs an emulator to
  # run it. Guarding on emulatorAvailable rather than canExecute keeps all three
  # shells installed when one exists, and skips them only when none does.
  postInstall = lib.optionalString (stdenv.hostPlatform.emulatorAvailable buildPackages) (
    let
      emulator = stdenv.hostPlatform.emulator buildPackages;
    in
    ''
      installShellCompletion --cmd mcap \
        --bash <(${emulator} $out/bin/mcap completion bash) \
        --fish <(${emulator} $out/bin/mcap completion fish) \
        --zsh <(${emulator} $out/bin/mcap completion zsh)
    ''
  );

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--use-github-releases"
      "--version-regex"
      "releases/mcap-cli/v(.*)"
    ];
  };

  meta = {
    description = "MCAP CLI tool to inspect and fix MCAP files";
    homepage = "https://github.com/foxglove/mcap";
    changelog = "https://github.com/foxglove/mcap/releases/tag/releases/mcap-cli/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      therishidesai
      stfl
    ];
    mainProgram = "mcap";
  };
})
