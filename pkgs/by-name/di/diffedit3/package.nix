{
  lib,
  rustPlatform,
  fetchCrate,
  testers,
  nix-update-script,
  diffedit3,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "diffedit3";
  version = "0.6.2";

  src = fetchCrate {
    inherit (finalAttrs) pname version;
    hash = "sha256-WhwnZ0ZQW/ipyR4d8Gnwgbk7OnVWprsWABjH2Bc2His=";
  };

  cargoHash = "sha256-geiBmVIQdEdIaC7eIJgf3KiDHD4OgsV6I3yQnR3PrbY=";

  passthru = {
    updateScript = nix-update-script { };
    tests = testers.testVersion {
      package = diffedit3;
    };
  };

  meta = {
    homepage = "https://github.com/ilyagr/diffedit3";
    description = "3-pane diff editor";
    license = lib.licenses.asl20;
    mainProgram = "diffedit3";
    maintainers = with lib.maintainers; [ thoughtpolice ];
  };
})
