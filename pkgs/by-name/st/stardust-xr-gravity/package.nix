{
  lib,
  fetchFromGitHub,
  rustPlatform,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "stardust-xr-gravity";
  version = "0.53.0";

  src = fetchFromGitHub {
    owner = "stardustxr";
    repo = "gravity";
    tag = finalAttrs.version;
    hash = "sha256-Vvw5trnMREdWCzYWHFgKgGEKJAgRGxMjcLaGqF84m1Q=";
  };

  __structuredAttrs = true;

  cargoHash = "sha256-j88uoIFH4zO9wYfkPKnbBp3n8vSoWmt0Dst+U+Zq0Zc=";

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Utility to launch apps and stardust clients at an offset";
    homepage = "https://stardustxr.org";
    license = lib.licenses.mit;
    mainProgram = "gravity";
    teams = with lib.teams; [ stardust-xr ];
    platforms = lib.platforms.unix;
  };
})
