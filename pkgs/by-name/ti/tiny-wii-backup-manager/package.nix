{
  lib,
  fetchFromGitHub,
  aws-lc,
  bzip2,
  libx11,
  libxcb,
  libxcursor,
  libxi,
  libxkbcommon,
  makeBinaryWrapper,
  nix-update-script,
  openssl,
  pkg-config,
  rustPackages_1_100,
  vulkan-loader,
  wayland,
  xdg-utils,
  xz,
  zenity,
  zlib,
  zstd,
}:

# Cargo.toml has rust-version = "1.100"
rustPackages_1_100.rustPlatform.buildRustPackage (finalAttrs: {
  pname = "tiny-wii-backup-manager";
  version = "6.3.0";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "mq1";
    repo = "TinyWiiBackupManager";
    tag = "v${finalAttrs.version}";
    hash = "sha256-o8wZSVoYn7S+y//ZSiHFXxlzUEhtwXoOrm7NKgN+9Hg=";
  };

  nativeBuildInputs = [
    makeBinaryWrapper
    pkg-config
  ];

  buildInputs = [
    aws-lc
    bzip2
    openssl
    xz
    zlib
    zstd
  ];

  cargoHash = "sha256-Yf9Pd/Lboo5ZoX0sbWSH3Vot+YBoqsvUDFJiFVXhQ+E=";

  # Upstream does not currently ship tests.
  doCheck = false;

  postInstall = ''
    install -Dm644 package/linux/AppDir/usr/share/applications/it.mq1.TinyWiiBackupManager.desktop \
      $out/share/applications/it.mq1.TinyWiiBackupManager.desktop
    install -Dm644 package/linux/it.mq1.TinyWiiBackupManager.metainfo.xml \
      $out/share/metainfo/it.mq1.TinyWiiBackupManager.metainfo.xml

    mkdir -p $out/share/icons
    cp -r package/linux/AppDir/usr/share/icons/hicolor $out/share/icons/

    wrapProgram $out/bin/TinyWiiBackupManager \
      --prefix PATH : ${
        lib.makeBinPath [
          xdg-utils
          zenity
        ]
      } \
      --prefix LD_LIBRARY_PATH : ${
        lib.makeLibraryPath [
          libx11
          libxcb
          libxcursor
          libxi
          libxkbcommon
          vulkan-loader
          wayland
        ]
      }
  '';

  buildFeatures = [ "dist-flatpak" ];
  buildNoDefaultFeatures = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Tiny game backup and homebrew app manager for the Wii";
    homepage = "https://github.com/mq1/TinyWiiBackupManager";
    changelog = "https://github.com/mq1/TinyWiiBackupManager/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ yisraeldov ];
    platforms = lib.platforms.linux;
    mainProgram = "TinyWiiBackupManager";
  };
})
