{
  lib,
  fetchFromGitHub,
  makeWrapper,
  rustPlatform,
  coreutils,
  vulkan-loader,
  wayland,
  pkg-config,
  udev,
  libv4l,
  dbus,
  pipewire,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "wluma";
  version = "5.0.4";

  src = fetchFromGitHub {
    owner = "max-baz";
    repo = "wluma";
    tag = finalAttrs.version;
    hash = "sha256-74DUlFkLK4RncESgKTmUfLH6aZPnDPzrISpJ8OKc0sg=";
  };

  postPatch = ''
    # Needs chmod and chgrp
    substituteInPlace 90-wluma-backlight.rules --replace-fail \
      'RUN+="/bin/' 'RUN+="${coreutils}/bin/'

    substituteInPlace wluma.service --replace-fail \
      'ExecStart=/usr/bin/wluma' 'ExecStart=${placeholder "out"}/bin/wluma'
  '';

  cargoHash = "sha256-SQwtziGI8/RLynrj6dqTsqqmBlYFU/wfnBfrkyiYK0k=";

  nativeBuildInputs = [
    makeWrapper
    pkg-config
    rustPlatform.bindgenHook
  ];

  buildInputs = [
    udev
    libv4l
    vulkan-loader
    dbus
    pipewire
  ];

  postInstall = ''
    install -Dm644 90-wluma-backlight.rules -t $out/lib/udev/rules.d
    install -Dm644 wluma.service -t $out/lib/systemd/user

    wrapProgram $out/bin/wluma \
      --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath [ wayland ]}"
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Automatic brightness adjustment based on screen contents and ALS";
    homepage = "https://github.com/max-baz/wluma";
    changelog = "https://github.com/max-baz/wluma/releases/tag/${finalAttrs.version}";
    license = lib.licenses.isc;
    maintainers = with lib.maintainers; [
      yshym
      jmc-figueira
      atemu
      Rishik-Y
    ];
    platforms = lib.platforms.linux;
    mainProgram = "wluma";
  };
})
