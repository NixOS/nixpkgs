{
  lib,
  rustPlatform,
  fetchFromGitHub,
  cacert,
  cmake,
  copyDesktopItems,
  gitMinimal,
  imagemagick,
  makeBinaryWrapper,
  makeDesktopItem,
  perl,
  pkg-config,
  aws-lc,
  alsa-utils,
  deno,
  ffmpeg,
  fontconfig,
  gallery-dl,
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

  helperTools = [
    deno
    ffmpeg
    gallery-dl
    yt-dlp
  ];

  desktopTools = [
    alsa-utils
    fontconfig
    glib
    pulseaudio
    systemd
    xdg-utils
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

  patches = [
    # Nix-specific: treat binaries under /nix/store as system-managed so MDM disables self-updates.
    ./disable-self-update.patch
    # Nix-specific: use Nix-provided helper binaries exclusively and disable MDM's helper downloader/auto-updater.
    ./use-system-helpers.patch
    # Nix-specific: write stable `misterdownloadmanager` in XDG autostart entries instead of immutable store paths,
    # and resolve `.misterdownloadmanager-wrapped` back to its wrapper for in-place restarts.
    ./fix-autostart-path.patch
    # Nix-specific: suppress automatic startup `nmhost --repair` and Chromium extension offers so declarative
    # native messaging manifests are not shadowed by per-user manifests pointing into the Nix store.
    ./disable-auto-browser-registration.patch
  ];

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
    copyDesktopItems
    gitMinimal
    imagemagick
    makeBinaryWrapper
    perl
    pkg-config
    rustPlatform.bindgenHook
  ];

  buildInputs = [
    aws-lc
    zstd
  ];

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

    mkdir -p "$out/lib/mozilla/native-messaging-hosts"
    substitute "${./firefox-native-messaging-host.json}" \
      "$out/lib/mozilla/native-messaging-hosts/com.misterdownloadmanager.host.json" \
      --replace-fail '@out@' "$out"

    mkdir -p "$out/etc/chromium/native-messaging-hosts" "$out/etc/opt/chrome/native-messaging-hosts"
    substitute "${./chromium-native-messaging-host.json}" \
      "$out/etc/chromium/native-messaging-hosts/com.misterdownloadmanager.host.json" \
      --replace-fail '@out@' "$out"
    install -Dm644 \
      "$out/etc/chromium/native-messaging-hosts/com.misterdownloadmanager.host.json" \
      "$out/etc/opt/chrome/native-messaging-hosts/com.misterdownloadmanager.host.json"

    wrapProgram $out/bin/misterdownloadmanager \
      --unset APPIMAGE \
      --prefix PATH : ${lib.makeBinPath helperTools} \
      --suffix PATH : ${lib.makeBinPath desktopTools} \
      --suffix XDG_DATA_DIRS : ${gsettings-desktop-schemas}/share/gsettings-schemas/${gsettings-desktop-schemas.name}

    wrapProgram $out/bin/misterdownloadmanager-cli \
      --unset APPIMAGE \
      --prefix PATH : ${lib.makeBinPath helperTools}
  '';

  postFixup = ''
    patchelf --add-rpath ${lib.makeLibraryPath dlopenLibs} $out/bin/.misterdownloadmanager-wrapped
  '';

  # Upstream enables fat LTO + codegen-units=1 in [profile.release] and tunes [profile.dev] for tests.
  checkType = "debug";

  nativeCheckInputs = [ cacert ];

  preCheck = ''
    export SSL_CERT_FILE="${cacert}/etc/ssl/certs/ca-bundle.crt"
    # Keep TMP/TEMP/TMPDIR separate from $NIX_BUILD_TOP so mdm-nmhost tests do not treat target/ as a temp dir.
    mkdir -p "$NIX_BUILD_TOP/check-tmp"
    export TMPDIR="$NIX_BUILD_TOP/check-tmp"
    export TMP="$TMPDIR"
    export TEMP="$TMPDIR"
  '';

  checkFlags = [
    # Assumes /usr/bin exists on the host filesystem.
    "--skip=proc::tests::a_helper_gets_the_package_folders_after_its_path"
    # Requires system fonts installed in the sandbox.
    "--skip=theme::glyph_tests::every_language_draws_its_marks"
    # Copies /bin/sh to misterdownloadmanager-nmhost, which fails under the sandbox's multicall busybox /bin/sh.
    "--skip=unix::host_copy_tests::the_helper_is_replaced_while_a_browser_runs_it"
  ];

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;
  versionCheckProgram = "${placeholder "out"}/bin/misterdownloadmanager-cli";

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Download manager with torrents, video downloads, and browser integration";
    homepage = "https://misterdownloadmanager.com";
    changelog = "https://github.com/anefzaoui/misterdownloadmanager/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [
      yeetologist
      kaayzouee
    ];
    mainProgram = "misterdownloadmanager";
    platforms = lib.platforms.linux;
  };
})
