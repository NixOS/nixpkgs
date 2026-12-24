{
  lib,
  rustPlatform,
  fetchFromGitHub,
  nix-update-script,
  pkg-config,
  udev,
  dbus,
  stdenv,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "mcumgr-client";
  version = "0.1.0";

  src = fetchFromGitHub {
    owner = "vouch-opensource";
    repo = "mcumgr-client";
    rev = "v${finalAttrs.version}";
    hash = "sha256-NFoG/6gZhAsHcf3tdDZ4D8tbWvBOUZpQkDmtOQmvKuI=";
  };

  cargoHash = "sha256-RVc9N/jVCWrgbdpKF9iuKbhUxi5sq7j6Pg+z0tJSSlE=";

  passthru.updateScript = nix-update-script { };

  nativeBuildInputs = [ pkg-config ];

  buildInputs = lib.optionals stdenv.hostPlatform.isLinux [
    dbus
    udev
  ];

  meta = {
    description = "Client for mcumgr commands";
    homepage = "https://github.com/vouch-opensource/mcumgr-client";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ otavio ];
    mainProgram = "mcumgr-client";
  };
})
