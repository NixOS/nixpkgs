{
  lib,
  rustPlatform,
  fetchFromGitHub,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "wireman";
  version = "0.6.0";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "preiter93";
    repo = "wireman";
    tag = "v${finalAttrs.version}";
    hash = "sha256-mx1btjvCAI01W5OgKH1Ejspdw556dGEXPWnpTZZDu/0=";
  };

  cargoHash = "sha256-UMAK2mWHoqOyEQa3nS/rIMbR9UYn/ot/p78il1sW+Jw=";

  cargoBuildFlags = [
    "--package"
    "wireman"
  ];
  cargoTestFlags = [ "--workspace" ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "TUI based gRPC client";
    homepage = "https://github.com/preiter93/wireman";
    changelog = "https://github.com/preiter93/wireman/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ preiter93 ];
    mainProgram = "wireman";
  };
})
