{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  alsa-lib,
  pipewire,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "vhost-device-sound";
  version = "0.4.0";

  src = fetchFromGitHub {
    owner = "rust-vmm";
    repo = "vhost-device";
    tag = "vhost-device-sound-v${finalAttrs.version}";
    hash = "sha256-9eLjjMwiLPCEXoOVqKs0pbvbJ8Isdx0GjquRaNq4LaM=";
  };

  cargoHash = "sha256-tNnet/2c84SOCNsF8wQ0SqazsL4XI6g0C3RGIuI2qvg=";

  nativeBuildInputs = [
    pkg-config
    rustPlatform.bindgenHook
  ];
  buildInputs = [
    alsa-lib
    pipewire
  ];

  buildNoDefaultFeatures = true;
  buildFeatures = [
    "alsa-backend"
    "pw-backend"
  ];

  cargoBuildFlags = [
    "--package"
    "vhost-device-sound"
  ];
  cargoTestFlags = [
    "--package"
    "vhost-device-sound"
  ];

  # Runs dbus-daemon, which tries to load config from /etc.
  doCheck = false;

  meta = {
    homepage = "https://github.com/rust-vmm/vhost-device/tree/main/vhost-device-sound";
    description = "virtio-sound device using the vhost-user protocol";
    license = [
      lib.licenses.asl20
      lib.licenses.bsd3
    ];
    maintainers = [ lib.maintainers.qyliss ];
    platforms = lib.platforms.unix;
  };
})
