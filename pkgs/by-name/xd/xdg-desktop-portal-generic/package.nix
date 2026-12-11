{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  pipewire,
  wayland,
  libxkbcommon,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "xdg-desktop-portal-generic";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "2.0.3";
=======
<<<<<<< HEAD
  version = "2.0.3";
=======
  version = "3.0.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "3.0.0";
=======
  version = "2.0.3";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "lamco-admin";
    repo = "xdg-desktop-portal-generic";
    rev = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-zcJunPOQ44UPsJ82IJi0nK07kZurHpazq5+OBGsd9Bw=";
=======
<<<<<<< HEAD
    hash = "sha256-zcJunPOQ44UPsJ82IJi0nK07kZurHpazq5+OBGsd9Bw=";
=======
    hash = "sha256-tCIO1sT3m8zLWPtj12wJPC7aj5bqOcOUhdG928mXEBs=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-tCIO1sT3m8zLWPtj12wJPC7aj5bqOcOUhdG928mXEBs=";
=======
    hash = "sha256-zcJunPOQ44UPsJ82IJi0nK07kZurHpazq5+OBGsd9Bw=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  __structuredAttrs = true;

  postPatch = ''
    substituteInPlace data/org.freedesktop.impl.portal.desktop.generic.service \
      --replace-fail '/usr/libexec/' '${placeholder "out"}/libexec/'

    substituteInPlace data/xdg-desktop-portal-generic.service \
      --replace-fail '/usr/libexec/' '${placeholder "out"}/libexec/'
  '';

<<<<<<< HEAD
<<<<<<< HEAD
  cargoHash = "sha256-QK9UGErz4SZpylnWMKVMCMbbi4KWBIbwIw5TO0NcCYM=";
=======
<<<<<<< HEAD
  cargoHash = "sha256-QK9UGErz4SZpylnWMKVMCMbbi4KWBIbwIw5TO0NcCYM=";
=======
  cargoHash = "sha256-+FTRoMmZDDuBoq5h8hnUSUx36UmlIcH1C1fggS/RhlI=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  cargoHash = "sha256-+FTRoMmZDDuBoq5h8hnUSUx36UmlIcH1C1fggS/RhlI=";
=======
  cargoHash = "sha256-QK9UGErz4SZpylnWMKVMCMbbi4KWBIbwIw5TO0NcCYM=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  nativeBuildInputs = [
    pkg-config
    rustPlatform.bindgenHook
  ];

  buildInputs = [
    pipewire
    wayland
    libxkbcommon
  ];

  postInstall = ''
    install -Dm644 data/generic.portal -t $out/share/xdg-desktop-portal/portals
    install -Dm644 data/org.freedesktop.impl.portal.desktop.generic.service -t $out/share/dbus-1/services
    install -Dm644 data/xdg-desktop-portal-generic.service -t $out/share/systemd/user

    mkdir -p $out/libexec
    mv $out/bin/xdg-desktop-portal-generic $out/libexec/
    rmdir $out/bin
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Generic XDG Desktop Portal backend for Wayland compositors";
    homepage = "https://github.com/lamco-admin/xdg-desktop-portal-generic";
    license = with lib.licenses; [
      mit
      asl20
    ];
    maintainers = with lib.maintainers; [ johnrtitor ];
    platforms = lib.platforms.linux;
  };
})
