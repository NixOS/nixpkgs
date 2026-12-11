{
  lib,
  fetchFromGitHub,
  rustPlatform,
  aws-lc,
  pkg-config,
  openssl,
  zstd,
  versionCheckHook,
  nix-update-script,
  distributed ? false,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  version = "0.21.0";
  pname = "sccache";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "mozilla";
    repo = "sccache";
    tag = "v${finalAttrs.version}";
    hash = "sha256-WkR7oVSVpr2RAiRULr0EEHZwb4zuZEvNVJthgxThmoI=";
  };

  cargoHash = "sha256-sFEYobNmhdfTQt+uXHQQx4RnQmmc0nB2bJToqauV1es=";

  buildFeatures = lib.optionals distributed [
    "dist-client"
    "dist-server"
  ];

  nativeBuildInputs = [
    pkg-config
  ];
  buildInputs = [
    aws-lc
    openssl
    zstd
  ];

  # Tests fail because of client server setup which is not possible inside the
  # pure environment, see https://github.com/mozilla/sccache/issues/460
  doCheck = false;

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Ccache with Cloud Storage";
    mainProgram = "sccache";
    homepage = "https://github.com/mozilla/sccache";
    changelog = "https://github.com/mozilla/sccache/releases/tag/${finalAttrs.src.tag}";
    maintainers = with lib.maintainers; [
      doronbehar
    ];
    license = lib.licenses.asl20;
  };
})
