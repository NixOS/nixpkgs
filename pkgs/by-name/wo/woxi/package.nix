{
  lib,
  rustPlatform,
  fetchCrate,
  nix-update-script,
  versionCheckHook,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "woxi";
  version = "0.5.0";

  __structuredAttrs = true;

  src = fetchCrate {
    inherit (finalAttrs) pname version;
    hash = "sha256-ipRqQhoPsTIzSX8ZCkF4+KLRG5ZQp3oD8CiHysqJt8w=";
  };

  cargoHash = "sha256-xgMwbqYTmzUTV1NUxgCiyuvoCgwm7l/u89ym1fRRveg=";

  # The test suite compares Woxi's output against the proprietary
  # `wolframscript` engine, which is unavailable in the sandbox.
  doCheck = false;

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Interpreter for a subset of the Wolfram Language";
    homepage = "https://github.com/ad-si/Woxi";
    changelog = "https://github.com/ad-si/Woxi/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.agpl3Plus;
    mainProgram = "woxi";
    maintainers = with lib.maintainers; [
      ad-si
      Dietr1ch
    ];
    platforms = lib.platforms.unix;
  };
})
