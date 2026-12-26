{
  lib,
  flutter341,
  fetchFromGitHub,
  copyDesktopItems,
  libayatana-appindicator,
  makeDesktopItem,
  dartUpdateScript,
  nix-update-script,
}:

flutter341.buildFlutterApplication (finalAttrs: {
  pname = "alisthelper";
  version = "0.2.0-unstable-2026-03-13";

  src = fetchFromGitHub {
    owner = "Xmarmalade";
    repo = "alisthelper";
    rev = "6d7e1acb86a5c67bcf86d99bc6034f130b1d04c2";
    hash = "sha256-EIE90R4lCnCLAi6D0YFdntB/tIhqKnoVhbqzk/4bj/k=";
  };

  pubspecLock = lib.importJSON ./pubspec.lock.json;

  nativeBuildInputs = [
    copyDesktopItems
  ];

  buildInputs = [ libayatana-appindicator ];

  preBuild = ''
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

  passthru.updateScript = dartUpdateScript {
    updater = nix-update-script {
      extraArgs = [ "--version=branch" ];
    };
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
