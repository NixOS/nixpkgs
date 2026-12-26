{
  lib,
  rustPlatform,
  fetchFromGitHub,
  fetchNpmDeps,
  cargo-tauri,
  nodejs,
  npmHooks,
  pkg-config,
  wrapGAppsHook3,
  gtk3,
  libayatana-appindicator,
  openssl,
  sqlite,
  webkitgtk_4_1,
  ffmpeg,
  mpv,
  yt-dlp,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "fred-tv";
  version = "1.9.1";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "Fredolx";
    repo = "open-tv";
    tag = "v${finalAttrs.version}";
    hash = "sha256-OhsjOGeqm7XzQRpkHJFUoLLEvs2QkFK82eLVm/9sl7I=";
  };

  cargoRoot = "src-tauri";
  buildAndTestSubdir = finalAttrs.cargoRoot;
  cargoHash = "sha256-E3e56AX9QjLOpWLi34LV+EFsJdnzBVMQW+z4bKTfh9U=";

  npmDeps = fetchNpmDeps {
    inherit (finalAttrs) src;
    hash = "sha256-druM8FwaRv0oY5ifvkfRK7pD8UTXnJ89djLOoWPGfy8=";
  };

  nativeBuildInputs = [
    cargo-tauri.hook
    nodejs
    npmHooks.npmConfigHook
    pkg-config
    wrapGAppsHook3
  ];

  buildInputs = [
    gtk3
    # Tauri probes AppIndicator when bundling even with the tray gated to macOS and Windows.
    libayatana-appindicator
    openssl
    sqlite
    webkitgtk_4_1
  ];

  env.LIBSQLITE3_SYS_USE_PKG_CONFIG = "1";

  # Tauri invokes ng directly, outside npm run.
  preBuild = ''
    export PATH="$PWD/node_modules/.bin:$PATH"
  '';

  postInstall = ''
    # Upstream's XDG entry matches AppStream and leaves renderer selection to WebKit.
    id=dev.fredol.open-tv
    rm "$out"/share/applications/*.desktop
    substitute flatpak/open_tv.desktop "$out/share/applications/$id.desktop" \
      --replace-fail "Exec=open_tv" "Exec=$out/bin/open_tv"

    # Tauri labels the 256px image as 256x256@2.
    icons="$out/share/icons/hicolor"
    mv "$icons/256x256@2" "$icons/256x256"
    for icon in "$icons"/*/apps/*.png; do
      mv "$icon" "$(dirname "$icon")/$id.png"
    done

    # AppStream disallows plaintext URLs in descriptions. The homepage has its own tag.
    mkdir -p "$out/share/metainfo"
    substitute "flatpak/$id.metainfo.xml" "$out/share/metainfo/$id.metainfo.xml" \
      --replace-fail " (https://github.com/Fredolx/open-tv)" ""
  '';

  preFixup = ''
    gappsWrapperArgs+=(--prefix PATH : ${
      lib.makeBinPath [
        mpv
        ffmpeg
        yt-dlp
      ]
    })
  '';

  meta = {
    description = "IPTV client with M3U and Xtream Codes support";
    homepage = "https://github.com/Fredolx/open-tv";
    changelog = "https://github.com/Fredolx/open-tv/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl2Only;
    mainProgram = "open_tv";
    maintainers = [ lib.maintainers.jannickr2j1 ];
    platforms = [ "x86_64-linux" ];
  };
})
