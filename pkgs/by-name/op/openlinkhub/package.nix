{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
  pkg-config,
  pipewire,
  udev,
  usbutils,
}:

buildGoModule (finalAttrs: {
  pname = "openlinkhub";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0.9.6";
=======
<<<<<<< HEAD
  version = "0.9.6";
=======
  version = "0.9.7";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0.9.7";
=======
  version = "0.9.6";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "jurkovic-nikola";
    repo = "OpenLinkHub";
    tag = finalAttrs.version;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-YkjJG2yKiuwYmMNbDbpi8aDPVJYtfVaU9Q8FOJMJ810=";
=======
<<<<<<< HEAD
    hash = "sha256-YkjJG2yKiuwYmMNbDbpi8aDPVJYtfVaU9Q8FOJMJ810=";
=======
    hash = "sha256-Zio60s+9QfhzvFiBYbzJk7nudnxrjaFVS53T12wgjy0=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-Zio60s+9QfhzvFiBYbzJk7nudnxrjaFVS53T12wgjy0=";
=======
    hash = "sha256-YkjJG2yKiuwYmMNbDbpi8aDPVJYtfVaU9Q8FOJMJ810=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  proxyVendor = true;
  vendorHash = "sha256-xpkrBPV7RoSGpptvVSFip4Mgb9w2hOQE9y33v9InB+E=";

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [
    pipewire
    udev
    usbutils
  ];

  env.CGO_CFLAGS_ALLOW = "-fno-strict-overflow";

  installPhase = ''
    runHook preInstall

    install -Dm 644 -t $out/etc/udev/rules.d 99-openlinkhub.rules
    install -Dm 755 -t $out/opt/OpenLinkHub $GOPATH/bin/OpenLinkHub

    cp -rt $out/opt/OpenLinkHub database static web

    mkdir -p $out/bin
    ln -st $out/bin $out/opt/OpenLinkHub/OpenLinkHub

    runHook postInstall
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    homepage = "https://github.com/jurkovic-nikola/OpenLinkHub";
    description = "Open source interface for iCUE LINK Hub and other Corsair AIOs, Hubs for Linux";
    changelog = "https://github.com/jurkovic-nikola/OpenLinkHub/releases/tag/${finalAttrs.version}";
    mainProgram = "OpenLinkHub";
    license = lib.licenses.gpl3Only;
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [
      bot-wxt1221
      mikaeladev
    ];
  };
})
