{
  lib,
  rustPlatform,
  fetchFromGitHub,
  aws-lc,
  openshell,
  versionCheckHook,
  pkg-config,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "openshell-driver-podman";
  inherit (openshell) version;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "ai-openshell";
    repo = "desktop";
    tag = "v${finalAttrs.version}";
    hash = "sha256-pRPqkd2G21etOanedeWk0xOyfe3rgVVdsDTx6zluqQY=";
  };

  cargoHash = "sha256-9vMLUJ37L/qR+bog0vkARw9wac5cOnfSNFCKLQrFDlM=";

  nativeBuildInputs = [
    pkg-config
    rustPlatform.bindgenHook
  ];

  buildInputs = [ aws-lc ];

  postPatch = ''
    # build scripts of the vendored openshell crates read ../../proto
    cp -r ${openshell.src}/proto "$cargoDepsCopy/proto"
  '';

  cargoBuildFlags = [
    "--package"
    "openshell-driver-podman"
  ];
  cargoTestFlags = finalAttrs.cargoBuildFlags;

  env = {
    # read by the vendored openshell-core at compile time
    OPENSHELL_GIT_VERSION = finalAttrs.version;
    OPENSHELL_IMAGE_TAG = finalAttrs.version;
  };

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  meta = {
    inherit (openshell.meta) license maintainers;
    description = "Podman compute driver launched by the OpenShell gateway";
    homepage = "https://github.com/ai-openshell/desktop";
    mainProgram = "openshell-driver-podman";
    platforms = lib.platforms.linux;
  };
})
