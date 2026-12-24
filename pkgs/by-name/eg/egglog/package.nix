{
  lib,
  rustPlatform,
  fetchFromGitHub,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "egglog";
  version = "3.0.0";

  src = fetchFromGitHub {
    owner = "egraphs-good";
    repo = "egglog";
    tag = "v${finalAttrs.version}";
    hash = "sha256-TY7GsN2Jh1P6tAf65dOtwXuK5Yhj68wqaKrGCXM6uU0=";
  };

  cargoHash = "sha256-ehjJ3wuhyvHR5LgrGWhwDVgBohIuIFXhLZ7x3akINhs=";

  useNextest = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Fixpoint reasoning system that unifies Datalog and equality saturation";
    mainProgram = "egglog";
    homepage = "https://github.com/egraphs-good/egglog";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      XBagon
      jinser
    ];
  };
})
