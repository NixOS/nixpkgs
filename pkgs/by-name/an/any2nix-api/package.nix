{
  fetchFromTangled,
  lib,
  nix-update-script,
  nixosTests,
  rustPlatform,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "any2nix-api";
  version = "0.1.5";
  __structuredAttrs = true;
  src = fetchFromTangled {
    did = "did:plc:6apx5fp53feyw3wp45cs3qm3";
    tag = "${finalAttrs.pname}-v${finalAttrs.version}";
    hash = "sha256-RfRxb1nSWbrLBt1/Pqu4wcqPlNac94J6GhtwWUzqxYg=";
  };
  cargoHash = "sha256-k+7FXcyn5hdW3da9xFMePaZZ90ET3zrq0HtSHgGdS0I=";
  buildAndTestSubdir = "any2nix-api";
  passthru = {
    tests = {
      inherit (nixosTests) any2nix-api;
    };
    updateScript = nix-update-script {
      extraArgs = [ "--version-regex=${finalAttrs.pname}-v(.*)" ];
    };
  };
  meta = {
    description = "JSON-based API for translating from different formats to Nix";
    homepage = "https://tangled.org/gs-101.dev/any2nix";
    changelog = "https://tangled.org/gs-101.dev/any2nix/tags/${finalAttrs.src.tag}";
    license = with lib.licenses; [
      gpl3Plus
    ];
    mainProgram = "any2nix-api";
    maintainers = with lib.maintainers; [
      gs-101
    ];
  };
})
