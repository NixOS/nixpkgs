{
  lib,
  fetchFromGitHub,
  rustPlatform,
  pkg-config,
  sqlite,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "kanban";
  version = "0.13.1";

  src = fetchFromGitHub {
    owner = "kanban-rs";
    repo = "kanban";
    tag = "v${finalAttrs.version}";
    hash = "sha256-DI1siH2NILXwhRqivYcsX1Lv4FUPOQQQfkJv3IibKSg=";
  };

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [ sqlite ];

  env.GIT_COMMIT_HASH = finalAttrs.src.rev;

  cargoHash = "sha256-VwEGSk2WEWdaCbVia7KbnopJlByLkFGfVwDAK87ILfc=";

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Terminal-based project management solution";
    longDescription = ''
      A terminal-based kanban/project management tool inspired by lazygit,
      built with Rust. Features include file persistence, keyboard-driven
      navigation, multi-select capabilities, and sprint management.
    '';
    homepage = "https://kanban.rs";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ fulsomenko ];
    mainProgram = "kanban";
    platforms = lib.platforms.all;
  };
})
