{
  lib,
  rustPlatform,
  fetchFromGitHub,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "calyx";
  version = "0.7.1-unstable-2026-11-17";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "calyxir";
    repo = "calyx";
    rev = "e1bca4bf6779ccc98b5099f9a2284ca3b0bef637";
    hash = "sha256-8CWc6bn9HQeE+FbYcaq/qM39yXk+HKaMhhJrHdMjDrw=";
  };

  cargoHash = "sha256-bzIcVMAwVuzCBjB/jzlkNIkp/Zegzzbl/Sl36vG0iJk=";

  cargoBuildFlags = [
    "--package=calyx"
    "--package=yxi"
    "--package=auxin"
  ];
  cargoTestFlags = finalAttrs.cargoBuildFlags;

  env.CALYX_PRIMITIVES_DIR = "${placeholder "out"}/share/calyx";

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--version=branch"
      # Ignore tags such as "push" and "list".
      "--version-regex=v([0-9.]+-unstable-.*)"
    ];
  };

  meta = {
    description = "Intermediate Language (IL) for Hardware Accelerator Generators";
    homepage = "https://calyxir.org";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ rcoeurjoly ];
    mainProgram = "calyx";
  };
})
