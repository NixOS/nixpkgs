{
  lib,
  rustPlatform,
  fetchFromCodeberg,
  pkg-config,
  dbus,
  systemdLibs,
  nix-update-script,
  versionCheckHook,
  nixosTests,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "bootvine";
  version = "0.5.0";
  __structuredAttrs = true;

  src = fetchFromCodeberg {
    owner = "wvhulle";
    repo = "bootvine";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Uozsvf5lkghSR+jz7nEOkGIZXuEQ+DbdkuFbWIyxMFc=";
  };

  cargoHash = "sha256-e+FFar/afYcDikEt/lWSAuBX/iPJtncWi1rNHnuLWfI=";

  cargoBuildFlags = [
    "--bin"
    "bootvine"
  ];

  nativeBuildInputs = [
    pkg-config
  ];

  buildInputs = [
    dbus
    systemdLibs
  ];

  postInstall = ''
    mkdir -p $out/lib/systemd/system
    cp -r bootvine-systemd/system-files/systemd/{bootvine.service,bootvine-shutdown.service,systemd-hibernate-resume.service.d} \
      $out/lib/systemd/system/
    substituteInPlace $(find $out/lib/systemd -type f) \
      --replace-fail /usr/bin/bootvine $out/bin/bootvine
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru = {
    updateScript = nix-update-script { };
    tests.nixos = nixosTests.bootvine;
  };

  meta = {
    changelog = "https://codeberg.org/wvhulle/bootvine/releases/tag/${finalAttrs.src.tag}";
    description = "Boot animation showing stages of systemd as a tree";
    homepage = "https://codeberg.org/wvhulle/bootvine";
    license = lib.licenses.gpl3Plus;
    mainProgram = "bootvine";
    maintainers = with lib.maintainers; [ wvhulle ];
    platforms = lib.platforms.linux;
  };
})
