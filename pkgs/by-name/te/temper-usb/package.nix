{
  lib,
  rustPlatform,
  fetchFromGitHub,
  versionCheckHook,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "temper-usb";
  version = "1.0.0";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "drupol";
    repo = "temper-usb";
    tag = finalAttrs.version;
    hash = "sha256-hJHP9qemu7qsAjjY8QRbq8u5bkSsk49AsTl9e9bOPW4=";
  };

  cargoHash = "sha256-W735PG0QRwMslmchns7kLXAVBgjZCMAt8rOqn7/1Lmo=";

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "A command-line utility for reading temperature and humidity from USB TEMPer sensors on Linux";
    homepage = "https://github.com/drupol/temper-usb";
    changelog = "https://github.com/drupol/temper-usb/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.eupl12;
    maintainers = with lib.maintainers; [ drupol ];
    mainProgram = "temper-usb";
  };
})
