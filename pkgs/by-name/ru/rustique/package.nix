{
  lib,
  rustPlatform,
  fetchFromGitHub,
  installShellFiles,
  cacert,
}:
let
  pname = "rustique";
  version = "0.6.2";

  src = fetchFromGitHub {
    owner = "Tekunogosu";
    repo = "Rustique";
    rev = "v${version}";
    hash = "sha256-TUXMPR0/QU9Z+7Sd98FAbMC85JTc6ZUsugCavYRktEg=";
  };

in
rustPlatform.buildRustPackage {
  inherit pname version src;
  __structuredAttrs = true;
  nativeBuildInputs = [
    installShellFiles
    cacert # needed for generating shell completions
  ];

  # tries to use clang and /usr/bin/mold
  # use the GNU toolchain from stdenv
  postPatch = "rm -vf .cargo/config.toml";
  cargoLock.lockFile = "${src}/Cargo.lock";

  postInstall = ''
    mv $out/bin/rustique-cli $out/bin/rustique

    # Rustique needs to write config files before doing anything
    export HOME=$(mktemp -d)
    $out/bin/rustique misc

    installShellCompletion --cmd rustique \
      --bash <($out/bin/rustique misc -g bash) \
      --fish <($out/bin/rustique misc -g fish) \
      --zsh <($out/bin/rustique misc -g zsh)
  '';

  meta = {
    description = "The best Vintage Story mod manager you've never used";
    homepage = "https://github.com/Tekunogosu/Rustique";
    changelog = "https://github.com/Tekunogosu/Rustique/blob/${src.rev}/changelog.md";
    license = lib.licenses.mit;
    mainProgram = "rustique";
  };
}
