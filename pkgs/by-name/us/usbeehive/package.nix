{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  udev,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "usbeehive";
  version = "0.12.1";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "abrauchli";
    repo = "usbeehive";
    tag = "v${finalAttrs.version}";
    hash = "sha256-zaGUIs/A6UXlsK8uSsMrsdTzQFfCDpsEmJB+lz2O7Pg=";
  };

  cargoHash = "sha256-4JO9WaVYvBBCt3hVdigMhXrtVOM5t7ZEvVgsOESTVhw=";

  nativeBuildInputs = [
    pkg-config
  ];

  buildInputs = [
    udev
  ];

  passthru.tests.dbus = finalAttrs.finalPackage.overrideAttrs {
    cargoBuildNoDefaultFeatures = true;
    cargoBuildFeatures = [ "dbus" ];
    cargoCheckNoDefaultFeatures = true;
    cargoCheckFeatures = [ "dbus" ];
  };

  meta = {
    description = "Tells you what each USB device on Linux can actually do";
    homepage = "https://github.com/abrauchli/usbeehive";
    changelog = "https://github.com/abrauchli/usbeehive/blob/master/CHANGELOG.md";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
    mainProgram = "usbeehive";
    maintainers = with lib.maintainers; [ toasteruwu ];
  };
})
