{
  lib,
  stdenv,
  fetchFromGitHub,
  coreutils,
  desktop-file-utils,
  ffmpeg-headless,
  nodejs,
  pkg-config,
  qt6,
  wayland,
  wayland-protocols,
  wayland-scanner,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "asciispace";
  version = "0.15.0";

  src = fetchFromGitHub {
    owner = "dr6m6";
    repo = "asciispace";
    tag = "v${finalAttrs.version}";
    hash = "sha256-BShTXZ9dxhOlgAzYU78MeV3WBHmOINL18wvNoaZ2QtM=";
  };

  __structuredAttrs = true;
  strictDeps = true;
  nativeBuildInputs = [
    nodejs
    pkg-config
    qt6.wrapQtAppsHook
    wayland-scanner
  ];

  buildInputs = [
    qt6.qtbase
    qt6.qtsvg
    wayland
  ];

  env.WAYLAND_PROTOCOLS = "${wayland-protocols}/share/wayland-protocols";
  enableParallelBuilding = true;
  buildFlags = [ "studio" ];

  doCheck = true;
  nativeCheckInputs = [
    desktop-file-utils
    ffmpeg-headless
  ];
  checkTarget = [
    "check-desktop"
    "check-studio-ui"
  ];
  postCheck = ''
    desktop-file-validate packaging/asciispace.desktop
  '';

  installFlags = [ "PREFIX=${placeholder "out"}" ];
  postInstall = ''
    substituteInPlace "$out/lib/asciispace/asciispace" \
      --replace-fail 'set -eu' 'set -eu
    export PATH="${
      lib.makeBinPath [
        coreutils
        nodejs
        ffmpeg-headless
      ]
    }:$PATH"'
  '';

  dontWrapQtApps = true;
  preFixup = ''
    wrapQtApp "$out/lib/asciispace/desktop/asciispace-studio"
  '';

  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck
    bash packaging/check-install.sh "$out"
    runHook postInstallCheck
  '';

  meta = {
    description = "Animated ASCII wallpapers for Linux";
    homepage = "https://github.com/dr6m6/asciispace";
    changelog = "https://github.com/dr6m6/asciispace/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl3Only;
    maintainers = [ lib.maintainers.dr6m6 ];
    mainProgram = "asciispace";
    platforms = lib.platforms.linux;
    badPlatforms = [ lib.systems.inspect.patterns.isBigEndian ];
  };
})
