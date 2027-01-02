{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  udev,
  versionCheckHook,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "vm-curator";
  version = "1.5.2";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "mroboff";
    repo = "vm-curator";
    tag = "v${finalAttrs.version}";
    hash = "sha256-URiDP+2o9U4E0O8DGrWSkgifxd9rq4mImjMyaNyLfqw=";
  };

  cargoHash = "sha256-6O7FPvxZg3CLtF4P8+cIZqBmBL+AGrnVvUKCX/cJGO8=";

  nativeBuildInputs = [ pkg-config ];
  buildInputs = [ udev ];

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Rust TUI for managing desktop QEMU/KVM virtual machines";
    homepage = "https://github.com/mroboff/vm-curator";
    changelog = "https://github.com/mroboff/vm-curator/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      rachalaraj
      mroboff
    ];
    mainProgram = "vm-curator";
    platforms = lib.platforms.linux;
  };
})
