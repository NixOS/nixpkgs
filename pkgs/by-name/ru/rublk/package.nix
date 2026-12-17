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
  version = "0.2.19";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "ublk-org";
    repo = "rublk";
    tag = "v${finalAttrs.version}";
    hash = "sha256-1fVxfVB7wg8INsqe+DNRzOz4MAD+/QXDGzlqhbCFSBk=";
  };

  cargoHash = "sha256-rWE6eAUup5W5MEYiZ8MbBzSoyo8IqtiFVGQcnSH8WCo=";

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
