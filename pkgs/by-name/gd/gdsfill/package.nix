{
  lib,
  fetchFromGitHub,
  rustPlatform,
  cmake,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "gdsfill";
  version = "0.1.12";

  src = fetchFromGitHub {
    owner = "aesc-silicon";
    repo = "gdsfill";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Fx5gV/FWHRRT9JwjLFNT/TCsIxlA1hcuH7CXtIuxalg=";
  };

  cargoHash = "sha256-okJeiIUvXduqep7ldYmLx/mDqZZtxZf4xasQ4vk5MnI=";

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    cmake
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Open-source dummy metal fill for GDSII layouts";
    homepage = "https://github.com/aesc-silicon/gdsfill";
    changelog = "https://github.com/aesc-silicon/gdsfill/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.agpl3Plus;
    maintainers = [
      lib.maintainers.MrAbhi19
    ];
    mainProgram = "gdsfill";
  };
})
