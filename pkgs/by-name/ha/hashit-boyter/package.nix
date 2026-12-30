{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
}:

buildGoModule (finalAttrs: {
  pname = "hashit";
  version = "1.5.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "boyter";
    repo = "hashit";
    rev = "v${finalAttrs.version}";
    hash = "sha256-B6oj8WO4CbQxJXHcBmEmshHMpUDSV5ny1zi7Z5/x3tU=";
  };

  vendorHash = null;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Cross-platform tool to compute hashes of files quickly";
    homepage = "https://github.com/boyter/hashit";
    license = lib.licenses.mit;
    mainProgram = "hashit";
    maintainers = [ lib.maintainers.jdannenberg ];
  };
})
