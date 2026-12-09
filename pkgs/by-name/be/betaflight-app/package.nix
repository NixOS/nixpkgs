{
  lib,
  rustPlatform,
  fetchFromGitHub,
  fetchNpmDeps,
  cargo-tauri,
  nodejs,
  npmHooks,
  pkg-config,
  wrapGAppsHook3,
  webkitgtk_4_1,
  glib-networking,
  udev,
  nix-update-script,
  udevCheckHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "betaflight-app";
  version = "2026.12.1";
  __structuredAttrs = true;
  src = fetchFromGitHub {
    owner = "betaflight";
    repo = "betaflight-app";
    tag = "${finalAttrs.version}";
    hash = "sha256-N233ZgcZBgfSiSCUaZhK7CUnd+kX5n7o935//EBetSY=";
  };

  cargoHash = "sha256-smQSwJ6WKYEgsQ0yIq+mk4UxVrs4oYhDaqmj9YwrXAc=";
  cargoRoot = "src-tauri";

  buildAndTestSubdir = finalAttrs.cargoRoot;

  npmDeps = fetchNpmDeps {
    inherit (finalAttrs) pname version src;
    hash = "sha256-z+5I5eC4xmqQuiffXF5qL5cPbGdpxPR6O5XvcmGT8+8=";
    fetcherVersion = 2;
  };

  nativeBuildInputs = [
    cargo-tauri.hook
    nodejs
    npmHooks.npmConfigHook
    pkg-config
    wrapGAppsHook3
  ];

  buildInputs = [
    webkitgtk_4_1
    glib-networking
    udev
  ];

  postPatch = ''
    # substitute the commit hash with the version as the app tries to call out to git for it.
    substituteInPlace scripts/git-commit-hash.ts \
      --replace-fail 'exec = execFileSync,' 'exec = () => "${finalAttrs.version}",'
    # edit the test to expect the version instead of a commit hash
    substituteInPlace test/scripts/git_commit_hash.test.ts \
      --replace-fail 'expect(getCommitHash()).toMatch(/^[0-9a-f]{4,40}$/);' \
                     'expect(getCommitHash()).toBe("${finalAttrs.version}");'
  '';

  checkPhase = ''
    runHook preCheck
    # Some tests can take a while to run on resource-constrained machines
    npx vitest run --testTimeout=30000
    runHook postCheck
  '';

  # include udev rules that allow usb flashing to flight controllers. usable as:
  # services.udev.packages = [ pkgs.betaflight-app ];
  nativeInstallCheckInputs = [ udevCheckHook ];
  doInstallCheck = true;
  postInstall = ''
    install -Dm444 ${./72-betaflight.rules} $out/lib/udev/rules.d/72-betaflight.rules
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Cross platform configuration and management application for the Betaflight firmware";
    mainProgram = "betaflight-app";
    longDescription = ''
      A crossplatform configuration and management application for the Betaflight flight control system.

      Various types of aircraft are supported by the tool and by Betaflight, e.g. quadcopters, hexacopters, octocopters and fixed-wing aircraft.
    '';
    homepage = "https://github.com/betaflight/betaflight-app";
    changelog = "https://betaflight.com/docs/category/release-notes";
    license = lib.licenses.gpl3;
    maintainers = with lib.maintainers; [
      wucke13
      issai
    ];
    platforms = lib.platforms.linux;
  };
})
