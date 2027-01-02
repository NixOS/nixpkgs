{
  lib,
  udev,
  stdenv,
  cacert,
  pkg-config,
  rustPlatform,
  fetchFromGitHub,
  versionCheckHook,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "zapp";
  version = "1.2.1";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "zsa";
    repo = "zapp";
    tag = "v${finalAttrs.version}";
    hash = "sha256-S2kDRBZKqHMxnyAVeXyKMszrgYcEUWtsjCPSXstzQgU=";
  };

  nativeBuildInputs = [
    pkg-config
  ];

  buildInputs = lib.optionals stdenv.hostPlatform.isLinux [
    udev
  ];

  nativeCheckInputs = lib.optionals stdenv.hostPlatform.isLinux [
    cacert
  ];

  cargoHash = "sha256-0+FVXlEoQgG99AuOOfS8F6NJSsyAahz8ClrH/8pDvno=";
  passthru.updateScript = nix-update-script { };
  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  meta = {
    description = "Flash ZSA keyboards from your terminal";
    homepage = "https://github.com/zsa/zapp";
    license = with lib.licenses; [
      mit
      commons-clause
    ];
    maintainers = with lib.maintainers; [ Mr-Stoneman ];
    mainProgram = "zapp";
  };
})
