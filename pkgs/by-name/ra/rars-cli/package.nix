{
  lib,
  stdenv,
  rustPlatform,
  fetchCrate,
  installShellFiles,
  python3,
  tzdata,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "rars-cli";
  version = "0.13.6";
  __structuredAttrs = true;

  src = fetchCrate {
    inherit (finalAttrs) pname version;
    unpack = false;
    hash = "sha256-r8wDv8v1Z/5g8JDSiJ2GXwf4Bvhl+Y2TcLSKbrmIOzM=";
  };

  cargoHash = "sha256-3SWQ8t+0vUi9ZEBDb5wnFmuNoUwU49CO9/2f4D7Z5N8=";

  nativeBuildInputs = [ installShellFiles ];
  nativeCheckInputs = [ python3 ] ++ lib.optional stdenv.hostPlatform.isDarwin python3.pkgs.xattr;
  env.TZDIR = "${tzdata}/share/zoneinfo";

  # The CLI tests use fixtures from the sibling library crate.
  prePatch = ''
    ln -s "$cargoDepsCopy"/source-registry-*/rars-* ../rars
  '';

  postInstall = ''
    installManPage man/*.1
    installShellCompletion --cmd rars \
      --bash completions/rars.bash \
      --fish completions/rars.fish \
      --zsh completions/_rars
  '';

  doInstallCheck = stdenv.buildPlatform.canExecute stdenv.hostPlatform;
  installCheckPhase = ''
    runHook preInstallCheck
    pushd "$TMPDIR"
    echo "Nixpkgs" > sample.txt
    "$out/bin/rars" a sample.rar sample.txt
    "$out/bin/unrars" t sample.rar
    "$out/bin/rars" x sample.rar out/
    cmp sample.txt out/sample.txt
    popd
    runHook postInstallCheck
  '';

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--url"
      "https://crates.io/api/v1/crates/rars-cli"
    ];
  };

  meta = {
    description = "Create, extract, test and repair RAR archives";
    homepage = "https://github.com/bitplane/rars";
    changelog = "https://github.com/bitplane/rars/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    maintainers = [ lib.maintainers.bitplane ];
    mainProgram = "rars";
  };
})
