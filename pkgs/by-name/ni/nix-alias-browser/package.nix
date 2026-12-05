{
  lib,
  buildGoModule,
  fetchFromGitHub,
  versionCheckHook,
}:

buildGoModule (finalAttrs: {
  pname = "nix-alias-browser";
  version = "0.1.1";

  src = fetchFromGitHub {
    owner = "rezadoz";
    repo = "nix-alias-browser";
    tag = "v${finalAttrs.version}";
    hash = "sha256-k1Ij9xfxTlN5UvOF2mOa3iG6/sNHzQK5hyZgptO++m0=";
  };

  vendorHash = "sha256-By+dEBQld/S9XXdrKqZJbN5XQwB/yoo/byjBZcbcMRY=";

  ldflags = [
    "-s"
    "-w"
    "-X main.version=${finalAttrs.version}"
  ];

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  meta = {
    description = "Searchable TUI for the shell aliases in your NixOS and Home Manager config";
    homepage = "https://github.com/rezadoz/nix-alias-browser";
    changelog = "https://github.com/rezadoz/nix-alias-browser/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ rezadoz ];
    mainProgram = "nix-alias-browser";
    platforms = lib.platforms.unix;
  };
})
