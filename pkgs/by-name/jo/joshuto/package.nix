{
  lib,
  rustPlatform,
  fetchFromGitHub,
  installShellFiles,
  stdenv,
  pkg-config,
  libgit2,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "joshuto";
  version = "0.9.9-unstable-2026-10-26";

  src = fetchFromGitHub {
    owner = "kamiyaa";
    repo = "joshuto";
    rev = "7de543e4dfb84dbdeccd7b66bd563022f87d3f39";
    hash = "sha256-Ff+P2yWGEL82oRdj0npol7wvHUpxtSs42LUUHR9Xa9I=";
  };

  cargoHash = "sha256-TBFx2l/MliQYsntyaMwA/C0eyQwCqOJqw90hK5J8j+4=";

  buildInputs = [ libgit2 ];

  nativeBuildInputs = [
    installShellFiles
    pkg-config
  ];

  # Opt out of forced system libs: libgit2-sys 0.16 (via shadow-rs) needs libgit2 1.7,
  # nixpkgs has 1.9. TODO: remove on next release, upstream already bumped libgit2-sys.
  dontCargoUseSystemLibs = true;

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd joshuto \
      --bash <($out/bin/joshuto completions bash) \
      --zsh <($out/bin/joshuto completions zsh) \
      --fish <($out/bin/joshuto completions fish)
  '';

  meta = {
    description = "Ranger-like terminal file manager written in Rust";
    homepage = "https://github.com/kamiyaa/joshuto";
    changelog = "https://github.com/kamiyaa/joshuto/releases/tag/${finalAttrs.src.rev}";
    license = lib.licenses.lgpl3Only;
    maintainers = with lib.maintainers; [
      totoroot
      xrelkd
    ];
    mainProgram = "joshuto";
  };
})
