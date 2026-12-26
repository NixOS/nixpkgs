{
  lib,
  rustPlatform,
  fetchFromGitHub,
  cmake,
  gitMinimal,
  copyDesktopItems,
  imagemagick,
  makeDesktopItem,
  makeWrapper,
  perl,
  pkg-config,
  aws-lc,
  alsa-utils,
  ffmpeg,
  fontconfig,
  glib,
  gsettings-desktop-schemas,
  libglvnd,
  libx11,
  libxcb,
  libxcursor,
  libxi,
  libxinerama,
  libxkbcommon,
  libxrandr,
  libxxf86vm,
  pulseaudio,
  systemd,
  vulkan-loader,
  wayland,
  xdg-utils,
  yt-dlp,
  zstd,
  versionCheckHook,
  nix-update-script,
}:

let
  dlopenLibs = [
    libglvnd
    libx11
    libxcb
    libxcursor
    libxi
    libxinerama
    libxkbcommon
    libxrandr
    libxxf86vm
    wayland
    vulkan-loader
  ];

  runtimeTools = [
    alsa-utils
    ffmpeg
    fontconfig
    glib
    pulseaudio
    systemd
    xdg-utils
    yt-dlp
  ];
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "misterdownloadmanager";
  version = "0.6.1";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "anefzaoui";
    repo = "misterdownloadmanager";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Gkg4uNnQ7q0V7jtV/kG6fTowvBcS9koZmLYXpM/1bWM=";
  };

  cargoHash = "sha256-uCIObl5ltonpX69V8GBNVTvsjrUmgE9zC60ThvEz3gw=";

  cargoBuildFlags = [
    "-p"
    "mdm-app"
    "-p"
    "mdm-nmhost"
    "-p"
    "mdm-cli"
    "-p"
    "mdm-mcp"
  ];

  nativeBuildInputs = [
    cmake
    gitMinimal
    copyDesktopItems
    imagemagick
    makeWrapper
    perl
    pkg-config
    rustPlatform.bindgenHook
  ];

  buildInputs = [
    aws-lc
    zstd
  ];

  postPatch = ''
    # Prevent in-place self-updates for Nix store binaries.
    substituteInPlace crates/tools/src/update.rs \
      --replace-fail '    let Some(path) = exe.to_str() else {' \
        '    if exe.starts_with("/nix/store/") {
            return Install::System;
        }
        let Some(path) = exe.to_str() else {'

    # Allow falling back to PATH helpers (yt-dlp, ffmpeg, gallery-dl) on NixOS, where
    # dynamically linked upstream helper binaries cannot run without nix-ld.
    substituteInPlace crates/tools/src/system.rs \
      --replace-fail 'pub(crate) fn without_own(name: &str, has_own: bool) -> Option<Installed> {
        if has_own {
            return None;
        }
        installed(name)
    }' \
        'pub(crate) fn without_own(name: &str, _has_own: bool) -> Option<Installed> {
        installed(name)
    }'

    # Prefer the wrapper path for autostart entries so they inherit the wrapped environment.
    substituteInPlace crates/app/src/unix.rs \
      --replace-fail '    std::env::var_os("APPIMAGE")
            .map(PathBuf::from)
            .or_else(|| std::env::current_exe().ok().map(present))' \
        '    std::env::var_os("MDM_PROGRAM")
            .map(PathBuf::from)
            .or_else(|| std::env::var_os("APPIMAGE").map(PathBuf::from))
            .or_else(|| std::env::current_exe().ok().map(present))'
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "misterdownloadmanager";
      desktopName = "Mister Download Manager";
      comment = "Download manager";
      exec = "misterdownloadmanager %U";
      icon = "misterdownloadmanager";
      startupWMClass = "misterdownloadmanager";
      categories = [
        "Network"
        "FileTransfer"
      ];
      mimeTypes = [
        "x-scheme-handler/magnet"
        "application/x-bittorrent"
      ];
      keywords = [
        "mdm"
        "idm"
        "download manager"
      ];
    })
  ];

  postInstall = ''
    install -Dm644 "art/Mister Download Manager.png" "$TMPDIR/mdm-icon.png"
    install -d $out/share/icons/hicolor/256x256/apps
    magick "$TMPDIR/mdm-icon.png" -resize 256x256 \
      $out/share/icons/hicolor/256x256/apps/misterdownloadmanager.png

    install -Dm644 crates/app/assets/icons/app/mdm-symbolic.svg \
      $out/share/icons/hicolor/scalable/apps/misterdownloadmanager-symbolic.svg

    wrapProgram $out/bin/misterdownloadmanager \
      --set MDM_PROGRAM $out/bin/misterdownloadmanager \
      --suffix PATH : ${lib.makeBinPath runtimeTools} \
      --suffix XDG_DATA_DIRS : ${gsettings-desktop-schemas}/share/gsettings-schemas/${gsettings-desktop-schemas.name}
  '';

  postFixup = ''
    patchelf --add-rpath ${lib.makeLibraryPath dlopenLibs} $out/bin/.misterdownloadmanager-wrapped
  '';

  # Upstream tests spawn local HTTP/FTP lab servers and exercise the GUI CLI.
  doCheck = false;

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;
  versionCheckProgram = "${placeholder "out"}/bin/misterdownloadmanager-cli";

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Download manager with torrents, video downloads, and browser integration";
    homepage = "https://misterdownloadmanager.com";
    changelog = "https://github.com/anefzaoui/misterdownloadmanager/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ yeetologist ];
    mainProgram = "misterdownloadmanager";
    platforms = lib.platforms.linux;
  };
})
