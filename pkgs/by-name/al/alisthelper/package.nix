{
  lib,
  flutter350,
  fetchFromGitHub,
  copyDesktopItems,
  pkg-config,
  gtk3,
  atk,
  pango,
  cairo,
  gdk-pixbuf,
  harfbuzz,
  fontconfig,
  freetype,
  glib,
  pixman,
  zlib,
  libpng,
  libx11,
  libxi,
  libxext,
  libxrender,
  xorgproto,
  libayatana-appindicator,
  makeDesktopItem,
  runCommand,
  yq-go,
  _experimental-update-script-combinators,
  nix-update-script,
}:

let
  # gtk+-3.0's pkg-config requires these transitive dev packages.
  gtkNativeDeps = [
    gtk3
    atk
    pango
    cairo
    gdk-pixbuf
    harfbuzz
    fontconfig
    freetype
    glib
    pixman
    zlib
    libpng
    libx11
    libxi
    libxext
    libxrender
    xorgproto
  ];
in
flutter350.buildFlutterApplication (finalAttrs: {
  pname = "alisthelper";
  version = "0.2.0-unstable-2026-12-28";

  src = fetchFromGitHub {
    owner = "Xmarmalade";
    repo = "alisthelper";
    rev = "96eecd25081b8c6a4e995b74c0e0b60983361b6c";
    hash = "sha256-NIN3QKVraMzY8ZdqhOPD9sF0Cj/ehElE4qCfl9KMO6g=";
  };

  pubspecLock = lib.importJSON ./pubspec.lock.json;

  nativeBuildInputs = [
    copyDesktopItems
  ];

  buildInputs = gtkNativeDeps ++ [ libayatana-appindicator ];

  preBuild = ''
    mkdir -p .bin
    makeWrapper ${lib.getExe pkg-config} "$PWD/.bin/pkg-config" \
      --prefix PKG_CONFIG_PATH : "${
        lib.concatMapStringsSep ":" (
          p: "${lib.getDev p}/lib/pkgconfig:${lib.getDev p}/share/pkgconfig"
        ) gtkNativeDeps
      }"
    export PATH="$PWD/.bin:$PATH"

    packageRun slang
    packageRun build_runner build --delete-conflicting-outputs
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "alisthelper";
      exec = "alisthelper";
      icon = "alisthelper";
      desktopName = "Alist Helper";
    })
  ];

  postInstall = ''
    install -D assets/alisthelper.png $out/share/icons/alisthelper.png
  '';

  passthru = {
    pubspecSource =
      runCommand "pubspec.lock.json"
        {
          inherit (finalAttrs) src;
          nativeBuildInputs = [ yq-go ];
        }
        ''
          yq eval --output-format=json --prettyPrint $src/pubspec.lock > "$out"
        '';
    updateScript = _experimental-update-script-combinators.sequence [
      (nix-update-script { extraArgs = [ "--version=branch" ]; })
      (
        (_experimental-update-script-combinators.copyAttrOutputToFile "alisthelper.pubspecSource" ./pubspec.lock.json)
        // {
          supportedFeatures = [ ];
        }
      )
    ];
  };

  meta = {
    description = "Designed to simplify the use of the desktop version of alist/openlist";
    homepage = "https://github.com/Xmarmalade/alisthelper";
    mainProgram = "alisthelper";
    license = lib.licenses.gpl3Plus;
    maintainers = [ ];
    platforms = lib.platforms.linux;
  };
})
