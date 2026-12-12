{
  lib,
  stdenv,
  fetchFromGitHub,
  makeWrapper,
  gradle,
  jre_minimal,
  sdl3,
}:
let
  jre = jre_minimal.override {
    modules = [
      "java.desktop"
      "java.logging"
    ];
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "mobapp-game";
  version = "0.9.8";

  src = fetchFromGitHub {
    owner = "vipaoL";
    repo = "mobapp-game";
    tag = "v${finalAttrs.version}";
    hash = "sha256-56NTPxyga9Vi6JhlZjBMkkxZEJU+6Pd1riymqXxril4=";
    fetchSubmodules = true;
  };

  mitmCache = gradle.fetchDeps {
    inherit (finalAttrs) pname;
    data = ./deps.json;
  };

  strictDeps = true;

  nativeBuildInputs = [
    gradle
    makeWrapper
  ];

  runtimeDeps = [
    sdl3
  ];

  postPatch = ''
    substituteInPlace desktop/build.gradle --replace-fail \
      'getVersionName()' "'v${finalAttrs.version}'"
  '';

  preConfigure = ''
    cd desktop
  '';

  gradleBuildTask = "jar";

  installPhase = ''
    runHook preInstall

    install -Dm644 build/libs/mobapp-game-desktop-*.jar \
      "$out"/share/mobapp-game/mobapp-game-desktop.jar
    install -Dm644 packaging/freedesktop/io.github.vipaol.mobapp-game.desktop \
      "$out"/share/applications/io.github.vipaol.mobapp-game.desktop
    install -Dm644 packaging/freedesktop/io.github.vipaol.mobapp-game.metainfo.xml \
      "$out"/share/metainfo/io.github.vipaol.mobapp-game.metainfo.xml
    install -Dm644 packaging/freedesktop/io.github.vipaol.mobapp-game.mime.xml \
      "$out"/share/mime/packages/io.github.vipaol.mobapp-game.xml
    install -Dm644 packaging/freedesktop/io.github.vipaol.mobapp-game.png \
      "$out"/share/icons/hicolor/256x256/apps/io.github.vipaol.mobapp-game.png

    mkdir -p "$out"/bin
    makeWrapper "${lib.getExe jre}" "$out"/bin/mobapp-game \
      --add-flags "-jar $out/share/mobapp-game/mobapp-game-desktop.jar" \
      --add-flags "--workdir \"\''${XDG_DATA_HOME:-\$HOME/.local/share}/mobapp-game\"" \
      --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath finalAttrs.runtimeDeps}

    runHook postInstall
  '';

  __darwinAllowLocalNetworking = true;
  __structuredAttrs = true;

  meta = {
    description = "A crossplatform game based on emini physics engine";
    homepage = "https://github.com/vipaoL/mobapp-game";
    changelog = "https://github.com/vipaoL/mobapp-game/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ ungeskriptet ];
    mainProgram = "mobapp-game";
  };
})
