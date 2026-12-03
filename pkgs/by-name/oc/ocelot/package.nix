{
  lib,
  stdenv,
  fetchFromGitHub,
  rustPlatform,
  installShellFiles,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "ocelot";
  version = "0.5.5";

  src = fetchFromGitHub {
    owner = "xrelkd";
    repo = "ocelot";
    tag = "v${finalAttrs.version}";
    hash = "sha256-CNfWN88HQrpSEZk4D3X+UXWIt6/4b0tm4i01q5b5E2c=";
  };

  cargoHash = "sha256-nZtONsao5S8P0rCz4X3m48LmK1yRTmGf3TTPa9+ilnI=";

  nativeBuildInputs = [
    installShellFiles
  ];

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd ocelot \
      --bash <($out/bin/ocelot completions bash) \
      --fish <($out/bin/ocelot completions fish) \
      --zsh  <($out/bin/ocelot completions zsh)
  '';

  __structuredAttrs = true;

  meta = {
    description = "Process supervisor and init system written in Rust Programming Language";
    homepage = "https://github.com/xrelkd/ocelot";
    license = lib.licenses.gpl3Only;
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [ xrelkd ];
    mainProgram = "ocelot";
  };
})
