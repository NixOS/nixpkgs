{
  rustPlatform,
  fetchFromGitHub,
  lib,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "vpkmerge-cli";
  version = "0.30.2";

  src = fetchFromGitHub {
    owner = "Slush97";
    repo = "vpkmerge";
    tag = "v${finalAttrs.version}";
    hash = "sha256-beyweRRI4V1lUlHubkj06xpoMC6XnDw0HZrRUcP+rP4=";
  };

  cargoHash = "sha256-tRRjcnjUryPMGrsk7ZVaHf1oFqytM3JlLsu7eaexQTs=";

  buildAndTestSubdir = "vpkmerge-cli";

  __structuredAttrs = true;

  meta = {
    description = "Command-line tool to combine and split Valve Pak (VPK) files";
    homepage = "https://github.com/Slush97/vpkmerge";
    license = lib.licenses.mit;
    mainProgram = "vpkmerge";
    maintainers = with lib.maintainers; [
      justdeeevin
      gegnep
    ];
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
})
