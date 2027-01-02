{
  aws-lc,
  fetchFromGitHub,
  installShellFiles,
  lib,
  nix-update-script,
  pkg-config,
  rustPlatform,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "lucida-downloader";
  version = "0.10.1";

  src = fetchFromGitHub {
    owner = "jelni";
    repo = "lucida-downloader";
    tag = "v${finalAttrs.version}";
    hash = "sha256-o+0RlhB52ucb4FJ+9Ys4SBtUM3xOV9AbCAgN2dIIpt8=";
  };

  passthru.updateScript = nix-update-script { };

  cargoHash = "sha256-d+qcemalUNytMlj7ynbMccv7EcLyJicrcSa8gfC6DyI=";

  nativeBuildInputs = [
    installShellFiles
    pkg-config
  ];

  buildInputs = [ aws-lc ];

  postInstall =
    let
      path = "target/*/release/build/lucida-downloader-*/out";
    in
    ''
      installShellCompletion \
        --bash ${path}/lucida.bash \
        --fish ${path}/lucida.fish \
        --zsh ${path}/_lucida
    '';

  meta = {
    description = "Multithreaded client for downloading music for free with lucida";
    homepage = "https://github.com/jelni/lucida-downloader";
    license = lib.licenses.agpl3Plus;
    mainProgram = "lucida";
    maintainers = with lib.maintainers; [
      jelni
      surfaceflinger
    ];
  };
})
