{
  lib,
  stdenvNoCC,
  fetchFromGitea,
  python3,
  makeDesktopItem,
  copyDesktopItems,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "linelf";
  version = "1.0.0";

  src = fetchFromGitea {
    domain = "codeberg.org";
    owner = "Tetragon4";
    repo = "linelf";
    rev = "v${finalAttrs.version}";
    hash = "sha256-3wLBUigkdRK6I+6QczgwAELYiRoPi5BGYRiby7N3epM=";
  };

  nativeBuildInputs = [
    copyDesktopItems
  ];

  buildInputs = [
    python3
  ];

  dontBuild = true;

  installPhase = ''
    runHook preInstall

    install -Dm755 linelf $out/bin/linelf

    runHook postInstall
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "linelf";
      exec = "linelf %F";
      icon = "linelf";
      desktopName = "LinELF";
      comment = "Selection-first modal text editor (LinELF Is Not ELF)";
      categories = [
        "Utility"
        "TextEditor"
      ];
      terminal = true;
    })
  ];

  meta = {
    description = "Selection-first modal text editor (LinELF Is Not ELF)";
    homepage = "https://codeberg.org/Tetragon4/linelf/src/branch/main";
    license = lib.licenses.mit; # Match your repo's LICENSE file
    maintainers = with lib.maintainers; [ tetragon4d ];
    mainProgram = "linelf";
    platforms = lib.platforms.unix;
  };
})

