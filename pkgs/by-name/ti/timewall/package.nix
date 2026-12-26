{
  lib,
  fetchFromGitHub,
  rustPlatform,
  installShellFiles,
  pkg-config,
  libheif,
  nix-update-script,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "timewall";
  version = "2.1.3";

  src = fetchFromGitHub {
    owner = "bcyran";
    repo = "timewall";
    tag = finalAttrs.version;
    hash = "sha256-LpWjpOmKpvlfLbqykN/+6DPntBf1YovZAE0c03JUyns=";
  };

  cargoHash = "sha256-PAFrSx69UllTu7Exm3O/nB78IfWl7v4yUPx0pzh+ADs=";

  nativeBuildInputs = [
    pkg-config
    installShellFiles
  ];

  buildInputs = [ libheif ];

  env.SHELL_COMPLETIONS_DIR = "completions";

  preBuild = ''
    mkdir $SHELL_COMPLETIONS_DIR
  '';

  postInstall = ''
    installShellCompletion \
      --bash $SHELL_COMPLETIONS_DIR/timewall.bash \
      --zsh $SHELL_COMPLETIONS_DIR/_timewall \
      --fish $SHELL_COMPLETIONS_DIR/timewall.fish
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Apple dynamic HEIF wallpapers on GNU/Linux";
    homepage = "https://github.com/bcyran/timewall";
    changelog = "https://github.com/bcyran/timewall/releases/tag/${finalAttrs.version}";
    license = lib.licenses.mit;
    mainProgram = "timewall";
    maintainers = with lib.maintainers; [ bcyran ];
  };
})
