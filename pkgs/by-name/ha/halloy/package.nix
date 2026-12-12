{
  lib,
  stdenv,
  fetchFromGitHub,
  copyDesktopItems,
  makeDesktopItem,
  libxkbcommon,
  makeBinaryWrapper,
  nix-update-script,
  sqlite,
  pkg-config,
  rustPlatform,
  vulkan-loader,
  wayland,
  libxi,
  libxcursor,
  libx11,
  libxcb,
  alsa-lib,
  zstd,
  aws-lc,

  # Halloy comes with native support for a Tor proxy using Arti
  # https://halloy.chat/configuration/proxy#tor
  withTor ? true,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "halloy";
  version = "2026.10.1";

  src = fetchFromGitHub {
    owner = "squidowl";
    repo = "halloy";
    tag = finalAttrs.version;
    hash = "sha256-A+Nu/5mQtUAdPoyZVN2+9gvt9qaPC9GZ7F8/GHHocQg=";
  };

  cargoHash = "sha256-ug4NNP9DcS5mRvv19qsiwcHBYeNpJcGvr60pYklF+gU=";

  buildFeatures = lib.optional withTor "tor";

  nativeBuildInputs = [
    copyDesktopItems
    makeBinaryWrapper
    pkg-config
  ];

  buildInputs = [
    sqlite
    aws-lc
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    alsa-lib
    libxkbcommon
    vulkan-loader
    wayland
    libx11
    libxcursor
    libxi
    libxcb
  ]
  ++ lib.optionals withTor [
    zstd
  ];

  desktopItems = [
    (makeDesktopItem {
      name = "org.squidowl.halloy";
      desktopName = "Halloy";
      comment = "IRC client written in Rust";
      icon = "org.squidowl.halloy";
      exec = finalAttrs.meta.mainProgram;
      terminal = false;
      mimeTypes = [
        "x-scheme-handler/irc"
        "x-scheme-handler/ircs"
        "x-scheme-handler/halloy"
      ];
      categories = [
        "Network"
        "IRCClient"
      ];
      keywords = [
        "IM"
        "Chat"
      ];
      startupWMClass = "org.squidowl.halloy";
    })
  ];

  postFixup = lib.optional stdenv.hostPlatform.isLinux (
    let
      rpathWayland = lib.makeLibraryPath [
        wayland
        vulkan-loader
        libxkbcommon
      ];
    in
    ''
      rpath=$(patchelf --print-rpath $out/bin/halloy)
      patchelf --set-rpath "$rpath:${rpathWayland}" $out/bin/halloy
    ''
  );

  postInstall = ''
    install -Dm644 assets/linux/icons/hicolor/128x128/apps/org.squidowl.halloy.png \
      $out/share/icons/hicolor/128x128/apps/org.squidowl.halloy.png
    install -Dm644 assets/linux/org.squidowl.halloy.appdata.xml -t $out/share/metainfo
  ''
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    APP_DIR="$out/Applications/Halloy.app/Contents"

    mkdir -p "$APP_DIR/MacOS"
    cp -r ${finalAttrs.src}/assets/macos/Halloy.app/Contents/* "$APP_DIR"

    substitute \
      "${finalAttrs.src}/assets/macos/Info.plist.in" \
      "$APP_DIR/Info.plist" \
      --replace-fail "{{ VERSION }}" "${finalAttrs.version}" \
      --replace-fail "{{ BUILD }}" "${finalAttrs.version}-nixpkgs"

    makeBinaryWrapper "$out/bin/halloy" "$APP_DIR/MacOS/halloy"
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "IRC application";
    homepage = "https://github.com/squidowl/halloy";
    changelog = "https://github.com/squidowl/halloy/blob/${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [
      fab
      iivusly
      ivyfanchiang
    ];
    mainProgram = "halloy";
  };
})
