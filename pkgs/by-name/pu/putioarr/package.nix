{
  lib,
  rustPlatform,
  fetchFromGitHub,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "putioarr";
  version = "0.6.17";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "wouterdebie";
    repo = "putioarr";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ZFVj0ubuC6cjKpVMpgCNkqH1bikVIuc0UFhodZt2KGA=";
  };

  cargoHash = "sha256-vK5O2s5r+tvinE1HBowEjVNYzD1UceQWYCZE0WrBN80=";

  meta = {
    description = "put.io to sonarr/radarr/whisparr proxy";
    homepage = "https://github.com/wouterdebie/putioarr";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.squat ];
    mainProgram = "putioarr";
  };
})
