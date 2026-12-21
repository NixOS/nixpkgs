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
  version = "0.7.1";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "Drackrath";
    repo = "Aurelia";
    tag = "v${finalAttrs.version}";
    hash = "sha256-GJCpr9r+SrD5hQLT8yOxMLg2v8ECw7zzErvtY7USbeA=";
  };

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [
    aws-lc
    dbus
    xz
    zstd
  ];

  cargoHash = "sha256-uB1Ht2D0YVc0+gcKT/npxUioup1R/yeUrZg4/MnI54w=";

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
