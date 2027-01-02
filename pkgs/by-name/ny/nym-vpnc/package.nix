{
  lib,
  rustPlatform,
  nym-vpnd,
  aws-lc,
  dbus,
  libmnl,
  libnftnl,
  pkg-config,
  protobuf,
  sqlite,
  versionCheckHook,
  zstd,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "nym-vpnc";

  __structuredAttrs = true;

  # Same Cargo workspace as the daemon, which the CLI must match.
  inherit (nym-vpnd)
    version
    src
    cargoRoot
    cargoDeps
    postPatch
    ;

  buildAndTestSubdir = finalAttrs.cargoRoot;

  cargoBuildFlags = [ "--package=nym-vpnc" ];

  # There is no git repository to read these from.
  env = {
    VERGEN_GIT_BRANCH = "HEAD";
    VERGEN_GIT_COMMIT_TIMESTAMP = "1970-01-01T00:00:00Z";
    VERGEN_GIT_SHA = finalAttrs.src.tag;
  };

  nativeBuildInputs = [
    pkg-config
    protobuf
  ];

  buildInputs = [
    aws-lc
    dbus
    libmnl
    libnftnl
    sqlite
    zstd
  ];

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  # The test suite needs network access.
  doCheck = false;

  meta = {
    description = "Command line client for the NymVPN daemon";
    homepage = "https://nymvpn.com";
    changelog = "https://github.com/nymtech/nym-vpn-client/releases/tag/nym-vpn-v${finalAttrs.version}";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ rachyandco ];
    mainProgram = "nym-vpnc";
    platforms = lib.platforms.linux;
  };
})
