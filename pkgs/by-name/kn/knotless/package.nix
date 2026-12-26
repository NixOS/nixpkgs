{
  lib,
  fetchgit,
  gitMinimal,
  makeBinaryWrapper,
  rustPackages_1_100,
  writeShellApplication,
  common-updater-scripts,
  nix-update,
  pkg-config,
  sqlite,
  zstd,
}:

# Requires Rust 1.100, switch back to rustPlatform when it is the default
rustPackages_1_100.rustPlatform.buildRustPackage (finalAttrs: {
  pname = "knotless";
  version = "0.20.0";

  src = fetchgit {
    url = "https://knotless.dev/chadtmiller.com/knotless";
    tag = "v${finalAttrs.version}";
    hash = "sha256-X9kKdFrj1T1v/tDKJhLvrkMaZGnWDiR7Mdt/yNixr5Q=";
  };

  cargoHash = "sha256-8LcXM5zoDktRiZYwvB4YE9yr/z5m4NCMcP1LdJr8X8I=";

  nativeBuildInputs = [
    makeBinaryWrapper
    pkg-config
  ];

  buildInputs = [
    # The tests run against knotless-serve, which stores its index in sqlite
    sqlite
    zstd
  ];

  # The client binaries, as upstream's deploy/build-client.sh ships them
  cargoBuildFlags = [
    "--package=knotless"
    "--package=knotless-mcp"
    "--package=knotless-run"
    "--package=knotless-triage"
    "--package=knotless-agent"
  ];
  # The integration tests (tests/*.rs) each start a reference PDS through
  # upstream's npm harness (harness/pds.mjs), so only the unit tests run
  cargoTestFlags = finalAttrs.cargoBuildFlags ++ [
    "--lib"
    "--bins"
  ];

  checkFlags = [
    # Sets an overlayfs xattr, which the build directory doesn't support
    "--skip=caches::tests::runs_side_by_side_and_main_keeps"
  ];

  nativeCheckInputs = [
    gitMinimal
  ];

  # They run git themselves, often as services; git-remote-knotless is
  # only ever run by git
  postInstall = ''
    for bin in knotless knotless-mcp knotless-run knotless-triage knotless-agent; do
      wrapProgram $out/bin/$bin --prefix PATH : ${lib.makeBinPath [ gitMinimal ]}
    done
  '';

  # The unit tests serve HTTP on 127.0.0.1
  __darwinAllowLocalNetworking = true;

  __structuredAttrs = true;
  strictDeps = true;

  # nix-update can't list the tags of a knotless.dev repository on its own
  passthru.updateScript = lib.getExe (writeShellApplication {
    name = "knotless-update";
    runtimeInputs = [
      common-updater-scripts
      nix-update
    ];
    text = ''
      TAG=$(list-git-tags --url="${finalAttrs.src.url}" | grep '^v[0-9]' | sort -V | tail -n1)
      nix-update knotless --version "''${TAG#v}"
    '';
  });

  meta = {
    description = "Git hosted natively in an atproto account, on any stock PDS";
    homepage = "https://knotless.dev/chadtmiller.com/knotless";
    changelog = "https://knotless.dev/chadtmiller.com/knotless/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = with lib.licenses; [
      mit
      asl20
    ];
    maintainers = [ lib.maintainers.esteve ];
    mainProgram = "knotless";
  };
})
