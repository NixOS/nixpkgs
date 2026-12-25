{
  lib,
  stdenv,
  fetchFromGitHub,
  pkg-config,
  sdl3,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "pelikan-na-rowerze";
  version = "0.1.0";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "cwelik67";
    repo = "pelikan-na-rowerze";
    tag = "v${finalAttrs.version}";
    hash = "sha256-CWgBDwtnFoXg0t+cRvVP5IUcXcF8AQUObT3lEKdZ/zM=";
  };

  nativeBuildInputs = [ pkg-config ];
  buildInputs = [ sdl3 ];

  buildPhase = ''
    runHook preBuild
    cc -O2 -Wall -Wextra -o pelikan-na-rowerze src/main.c $(pkg-config --cflags --libs sdl3) -lm
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    install -Dm755 pelikan-na-rowerze $out/bin/pelikan-na-rowerze
    install -Dm644 assets/pelikan.svg $out/share/pelikan-na-rowerze/pelikan.svg
    install -Dm644 assets/pelikan.svg $out/share/icons/hicolor/scalable/apps/pelikan-na-rowerze.svg
    install -Dm644 pelikan-na-rowerze.desktop $out/share/applications/pelikan-na-rowerze.desktop
    runHook postInstall
  '';

  meta = {
    description = "Hand-written SVG pelican on a bicycle, rendered by an own SDL3 SVG renderer";
    homepage = "https://github.com/cwelik67/pelikan-na-rowerze";
    changelog = "https://github.com/cwelik67/pelikan-na-rowerze/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    mainProgram = "pelikan-na-rowerze";
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [ cwelik67 ];
  };
})
