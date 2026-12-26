{
  lib,
  fetchFromGitHub,
  flutter350,
  makeWrapper,
  copyDesktopItems,
  makeDesktopItem,
  librsvg,

  gtk3,
  glib,
  gdk-pixbuf,
  pango,
  cairo,
  atk,
  xz,
  libglvnd,
  fontconfig,
  freetype,
  hicolor-icon-theme,

  linyaps,
}:

flutter350.buildFlutterApplication (finalAttrs: {
  pname = "linglong-store";
  version = "3.7.0";

  src = fetchFromGitHub {
    owner = "HanHan666666";
    repo = "flutter-linglong-store";
    tag = "v${finalAttrs.version}";
    hash = "sha256-PhoSoX2WwjiM9kfZcbfK7ZbgvCd1K9//uGVaSRt2rcI=";
  };

  pubspecLock = lib.importJSON ./pubspec.lock.json;
  gitHashes = {
    app_data_migrations = "sha256-S5Q6X7GaeW5b06n4Y1QLi6vD5AiDbJ4YsTou1N+AQf8=";
  };

  nativeBuildInputs = [
    makeWrapper
    copyDesktopItems
    librsvg
  ];

  buildInputs = [
    gtk3
    glib
    gdk-pixbuf
    pango
    cairo
    atk
    xz
    libglvnd
    fontconfig
    freetype
    hicolor-icon-theme
  ];

  postPatch = ''
    # Upstream hardcodes the privilege-escalation target; replace it with the ll-cli wrapper script from the Nix store.
    for f in linux/privileged_helper/helper_main.cc \
             linux/privileged_helper/helper_task_runner.cc; do
      substituteInPlace "$f" --replace-fail "/usr/bin/ll-cli" "${lib.getExe linyaps}"
    done
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "linglong-store";
      desktopName = "Linyaps Store Community Edition";
      genericName = "Application Store";
      comment = "Browse, install, and manage Linyaps applications";
      exec = "linglong-store %u";
      icon = "linglong-store";
      categories = [
        "System"
        "PackageManager"
      ];
      mimeTypes = [ "x-scheme-handler/og" ];
      startupWMClass = "com.dongpl.linglong-store.v2";
      terminal = false;
    })
  ];

  postInstall = ''
    mkdir -p $out/share/icons/hicolor/256x256/apps
    rsvg-convert -w 256 -h 256 assets/icons/logo.svg \
      -o $out/share/icons/hicolor/256x256/apps/linglong-store.png
  '';

  postFixup = ''
    makeWrapper $out/app/${finalAttrs.pname}/linglong_store $out/bin/linglong-store \
      --prefix PATH : ${lib.makeBinPath [ linyaps ]}
  '';

  meta = {
    description = "Linyaps Store Community Edition (Flutter)";
    homepage = "https://github.com/HanHan666666/flutter-linglong-store";
    changelog = "https://github.com/HanHan666666/flutter-linglong-store/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    mainProgram = "linglong-store";
    maintainers = with lib.maintainers; [ zehuajun ];
  };
})
