{
  lib,
  flutter350,
  fetchFromGitHub,
  pulseaudio,
  copyDesktopItems,
  makeDesktopItem,
}:

flutter350.buildFlutterApplication (finalAttrs: {
  pname = "morsey";
  version = "1.0.0";

  src = fetchFromGitHub {
    owner = "dj-on-github";
    repo = "morsey";
    tag = "v${finalAttrs.version}";
    hash = "sha256-G/m7vaTcfrrIqvXcORFOhMcyAGBlMw9nkFtkt4hG5/c=";
  };

  pubspecLock = lib.importJSON ./pubspec.lock.json;

  nativeBuildInputs = [ copyDesktopItems ];

  extraWrapProgramArgs = [
    "--prefix"
    "PATH"
    ":"
    (lib.makeBinPath [ pulseaudio ])
  ];

  desktopItems = [
    (makeDesktopItem {
      name = "morsey";
      desktopName = "Morsey";
      genericName = "Morse code trainer";
      exec = "morsey";
      icon = "morsey";
      type = "Application";
      terminal = false;
      comment = "Morse code trainer with USB iambic key support";
      categories = [
        "Education"
        "HamRadio"
      ];
      startupWMClass = "com.deadhat.morsey";
    })
  ];

  postInstall = ''
    install -Dm644 assets/icon/morsey_icon.png $out/share/icons/hicolor/1024x1024/apps/morsey.png
  '';

  doCheck = true;

  checkPhase = ''
    runHook preCheck
    flutter test --no-pub
    runHook postCheck
  '';

  passthru.updateScript = ./update.sh;

  meta = {
    description = "Morse code trainer with USB iambic key support";
    homepage = "https://github.com/dj-on-github/morsey";
    changelog = "https://github.com/dj-on-github/morsey/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl2Only;
    maintainers = with lib.maintainers; [ pmw ];
    mainProgram = "morsey";
    platforms = lib.platforms.linux;
  };
})
