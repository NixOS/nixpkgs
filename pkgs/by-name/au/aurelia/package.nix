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
}:

rustPackages_1_100.rustPlatform.buildRustPackage (finalAttrs: {
  pname = "aurelia";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0.5.7";
=======
<<<<<<< HEAD
  version = "0.5.7";
=======
  version = "0.6.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0.6.0";
=======
  version = "0.5.7";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "Drackrath";
    repo = "Aurelia";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-9qgTdFaGWKDVGnhFx0dJqJnoEQJvC88V8uy8uSgIaeA=";
=======
<<<<<<< HEAD
    hash = "sha256-9qgTdFaGWKDVGnhFx0dJqJnoEQJvC88V8uy8uSgIaeA=";
=======
    hash = "sha256-ZPgu8AWo11PXaxb734FWBAL9q3l6VOgHs8dDEFsHSAw=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-ZPgu8AWo11PXaxb734FWBAL9q3l6VOgHs8dDEFsHSAw=";
=======
    hash = "sha256-9qgTdFaGWKDVGnhFx0dJqJnoEQJvC88V8uy8uSgIaeA=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [
    aws-lc
    dbus
    xz
  ];

<<<<<<< HEAD
<<<<<<< HEAD
  cargoHash = "sha256-eNpYSVqWdFI/Lt6ys+ttVtN6oPRz+Dg0NUekZ4oGHFQ=";
=======
<<<<<<< HEAD
  cargoHash = "sha256-eNpYSVqWdFI/Lt6ys+ttVtN6oPRz+Dg0NUekZ4oGHFQ=";
=======
  cargoHash = "sha256-OtrGVE/RHzVBF0/wpMEfv43gSD4EMLdznzcyDNADr40=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  cargoHash = "sha256-OtrGVE/RHzVBF0/wpMEfv43gSD4EMLdznzcyDNADr40=";
=======
  cargoHash = "sha256-eNpYSVqWdFI/Lt6ys+ttVtN6oPRz+Dg0NUekZ4oGHFQ=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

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
