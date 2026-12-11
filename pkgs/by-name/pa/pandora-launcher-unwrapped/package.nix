{
  addDriverRunpath,
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  imagemagick,
  patchelf,
  pkg-config,

  alsa-lib,
  aws-lc,
  dbus,
  fontconfig,
  libGL,
  libseccomp,
  libxcb,
  libxkbcommon,
  openssl,
  sqlite,
  udev,
  vulkan-loader,
  wayland,
  zstd,

  copyDesktopItems,
  makeDesktopItem,

  apple-sdk_15,

  msaClientID ? null,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "pandora-launcher-unwrapped";
  version = "6.0.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "Moulberry";
    repo = "PandoraLauncher";
    tag = "v${finalAttrs.version}";
    hash = "sha256-kSWlvcGQ77hHgUnBEWZ1nSLVCKJPIXO51jEWQHwnL+E=";
  };

  # Currently the client id is hardcoded and must be patched like this.
  postPatch = lib.optionalString (msaClientID != null) ''
    substituteInPlace crates/auth/src/constants.rs \
      --replace-fail \
      'pub const CLIENT_ID: &str = "e5226706-5096-431d-9516-ae48fe263401";' \
      'pub const CLIENT_ID: &str = "${msaClientID}";'
  '';

  nativeBuildInputs = [
    rustPlatform.bindgenHook
    copyDesktopItems

    imagemagick
    patchelf
    pkg-config
  ];

  buildInputs = [
    aws-lc
    fontconfig
    openssl
    sqlite
    zstd
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    alsa-lib
    dbus
    libseccomp
    libxcb
    libxkbcommon
    udev
    wayland
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    apple-sdk_15
  ];

  doCheck = false; # there aren't any tests

  env.OPENSSL_NO_VENDOR = true;

  dontUpdateAutotoolsGnuConfigScripts = true; # will modify vendor dir, which cargo doesn't allow
  cargoVendorDir = "vendor"; # everything is vendored in-tree
  dontCargoSetupPostUnpack = true;

  desktopItems = lib.singleton (makeDesktopItem {
    name = "com.moulberry.pandoralauncher";
    desktopName = "Pandora Launcher";
    genericName = "Unofficial Minecraft Launcher";
    exec = "pandora_launcher";
    icon = "pandora_launcher";
  });

  postInstall = ''
    for size in 16 24 32 48 64 128 256; do
      geometry="$size"x"$size"
      mkdir -p "$out/share/icons/hicolor/$geometry/apps"
      magick -background none package/windows.svg -resize "$geometry" \
        "$out/share/icons/hicolor/$geometry/apps/pandora_launcher.png"
    done
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======

    install -Dm644 package/flatpak/com.moulberry.PandoraLauncher.metainfo.xml -t $out/share/metainfo
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======

    install -Dm644 package/flatpak/com.moulberry.PandoraLauncher.metainfo.xml -t $out/share/metainfo
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  '';

  doInstallCheck = true;

  installCheckPhase =
    let
      expectedOutput = builtins.toFile "pandora-launcher-help-expected" ''
        Usage: pandora_launcher [OPTIONS]

        Options:
              --run-instance <RUN_INSTANCE>  Instance to launch, instead of opening the launcher
          -h, --help                         Print help
      '';
    in
    ''
      runHook preInstallCheck

      diff <($out/bin/pandora_launcher --help) ${expectedOutput}

      runHook postInstallCheck
    '';

  postFixup = lib.optionalString stdenv.hostPlatform.isLinux ''
    patchelf --add-rpath "${addDriverRunpath.driverLink}/lib:${
      lib.makeLibraryPath [
        libGL
        vulkan-loader
        wayland
      ]
    }" $out/bin/pandora_launcher
  '';

  meta = {
    description = "Minecraft launcher that balances ease-of-use with powerful instance management features";
    homepage = "https://github.com/Moulberry/PandoraLauncher";
    changelog = "https://github.com/Moulberry/PandoraLauncher/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      dtomvan
      eveeifyeve
    ];
    mainProgram = "pandora_launcher";
  };
})
