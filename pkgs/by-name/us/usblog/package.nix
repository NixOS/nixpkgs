{
  lib,
  rustPlatform,
  fetchFromGitHub,
  nix-update-script,
  versionCheckHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "usblog";
  version = "0.4.1";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "inradii";
    repo = "usblog";
    tag = finalAttrs.version;
    hash = "sha256-Qfl6vXpSA+WLP7Lj0k9zz42LZJLGLpbgEEClvkc2AJI=";
  };

  cargoHash = "sha256-0YGKs4Dsltn7aEzN0Z4R55JD8rT+gHBUYujHpiCvG1E=";

  nativeInstallCheckInputs = [ versionCheckHook ];

  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "USB event collection and diff tool for Linux";
    homepage = "https://github.com/inradii/usblog";
    changelog = "https://github.com/inradii/usblog/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ fab ];
    mainProgram = "usblog";
    platforms = lib.platforms.linux;
  };
})
