{
  lib,
  stdenv,
  rustPackages_1_100,
  fetchFromGitHub,
  aws-lc,
  cacert,
  dbus,
  nix-update-script,
  pkg-config,
  versionCheckHook,
  writableTmpDirAsHomeHook,
  xz,
  zstd,
}:

rustPackages_1_100.rustPlatform.buildRustPackage (finalAttrs: {
  pname = "aurelia";
  version = "0.7.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "Drackrath";
    repo = "Aurelia";
    tag = "v${finalAttrs.version}";
    hash = "sha256-eF0w53mYvQDsOzkVuRDMSuHQrfGnhO8NMXIjeHrKr7A=";
  };

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [
    aws-lc
    dbus
    xz
    zstd
  ];

  cargoHash = "sha256-t0mANq9kzGlP2PFIdIyBWvl02pu7SbBEMKpNrjPhTCA=";

  nativeCheckInputs = [
    cacert
    writableTmpDirAsHomeHook
  ];

  # Tests start HTTP servers on localhost
  __darwinAllowLocalNetworking = true;

  checkFlags = lib.optionals stdenv.hostPlatform.isDarwin [
    # Calls /usr/bin/plutil, which isn't available in the sandbox
    "--skip=launch::stages::resolve_components::tests::app_bundle::native_runner_reads_binary_info_plists"
  ];

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  checkType = "debug";

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Headless command-line Steam client";
    homepage = "https://github.com/Drackrath/Aurelia";
    changelog = "https://github.com/Drackrath/Aurelia/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ keenanweaver ];
    platforms = lib.platforms.unix;
    mainProgram = "aurelia";
  };
})
