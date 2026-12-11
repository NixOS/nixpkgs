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
<<<<<<< HEAD
<<<<<<< HEAD
  rustPlatform,
=======
<<<<<<< HEAD
  rustPlatform,
=======
  rustPackages_1_100,
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  rustPackages_1_100,
=======
  rustPlatform,
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  vulkan-loader,
  wayland,
  xdg-utils,
  xz,
  zenity,
  zlib,
  zstd,
}:

<<<<<<< HEAD
<<<<<<< HEAD
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "tiny-wii-backup-manager";
  version = "6.2.0";
=======
<<<<<<< HEAD
<<<<<<< HEAD
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "tiny-wii-backup-manager";
  version = "6.2.0";
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
# Cargo.toml has rust-version = "1.100"
rustPackages_1_100.rustPlatform.buildRustPackage (finalAttrs: {
  pname = "tiny-wii-backup-manager";
  version = "6.3.0";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "tiny-wii-backup-manager";
  version = "6.2.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "mq1";
    repo = "TinyWiiBackupManager";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-df4MYTBiDDaFNfCakJ68Xjjnvbw23zixoSi9ZW5F7Js=";
=======
<<<<<<< HEAD
    hash = "sha256-df4MYTBiDDaFNfCakJ68Xjjnvbw23zixoSi9ZW5F7Js=";
=======
    hash = "sha256-o8wZSVoYn7S+y//ZSiHFXxlzUEhtwXoOrm7NKgN+9Hg=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-o8wZSVoYn7S+y//ZSiHFXxlzUEhtwXoOrm7NKgN+9Hg=";
=======
    hash = "sha256-df4MYTBiDDaFNfCakJ68Xjjnvbw23zixoSi9ZW5F7Js=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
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

<<<<<<< HEAD
<<<<<<< HEAD
  cargoHash = "sha256-ljildHQccDyZlbJyrS38FZLY2bgDomkwHHTAJ6JdHQ4=";
=======
<<<<<<< HEAD
  cargoHash = "sha256-ljildHQccDyZlbJyrS38FZLY2bgDomkwHHTAJ6JdHQ4=";
=======
  cargoHash = "sha256-Yf9Pd/Lboo5ZoX0sbWSH3Vot+YBoqsvUDFJiFVXhQ+E=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  cargoHash = "sha256-Yf9Pd/Lboo5ZoX0sbWSH3Vot+YBoqsvUDFJiFVXhQ+E=";
=======
  cargoHash = "sha256-ljildHQccDyZlbJyrS38FZLY2bgDomkwHHTAJ6JdHQ4=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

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
<<<<<<< HEAD
<<<<<<< HEAD
      --set-default TWBM_DISABLE_UPDATES 1 \
=======
<<<<<<< HEAD
      --set-default TWBM_DISABLE_UPDATES 1 \
=======
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
      --set-default TWBM_DISABLE_UPDATES 1 \
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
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
