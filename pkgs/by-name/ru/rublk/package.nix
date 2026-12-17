{
  lib,
  fetchFromGitHub,
  rustPlatform,
  versionCheckHook,
  autoPatchelfHook,
  ocl-icd,
  libgcc,
  nix-update-script,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "rublk";
  version = "0.3.0";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "ublk-org";
    repo = "rublk";
    tag = "v${finalAttrs.version}";
    hash = "sha256-6N/hUSR7wuKfAqxnD+kijAXlnopoiUoyCGy+Z7l+VTM=";
  };

  cargoHash = "sha256-iplpZzjXFp5dzHvxVSf6Wsr2YNrZ5i3aDHD1n3drBq8=";

  nativeBuildInputs = [
    rustPlatform.bindgenHook
    autoPatchelfHook
  ];

  buildInputs = [ libgcc ];

  runtimeDependencies = [ ocl-icd ];

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Rust block device in userspace";
    homepage = "https://github.com/ublk-org/rublk";
    changelog = "https://github.com/ublk-org/rublk/releases/tag/v${finalAttrs.version}";
    mainProgram = "rublk";
    platforms = lib.platforms.linux;
    license = lib.licenses.gpl2Plus;
    maintainers = [ lib.maintainers.skyesoss ];
  };
})
