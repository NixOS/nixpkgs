{
  lib,
  stdenv,
  fetchFromGitHub,
  nix-update-script,
  autoreconfHook,
  autoconf-archive,
  pkg-config,
  wrapGAppsHook3,
  libepoxy,
}:

stdenv.mkDerivation (finalAttrs: {
  version = "0.53.0";
  pname = "xcpc";

  src = fetchFromGitHub {
    owner = "ponceto";
    repo = "xcpc-emulator";
    rev = "xcpc-${finalAttrs.version}";
    hash = "sha256-v4ReecpOynlGFNax+Z0Vng5wqvT92fdPr2fSZfbDeRU=";
  };

  nativeBuildInputs = [
    autoreconfHook
    autoconf-archive
    wrapGAppsHook3
    pkg-config
  ];

  buildInputs = [ libepoxy ];

  # upstream also has old date tags like xcpc-20070122
  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--version-regex"
      "^xcpc-([0-9]+\\.[0-9.]+)$"
    ];
  };

  postInstall = ''
    install -D $out/share/pixmaps/xcpc.png -t $out/share/icons/hicolor/64x64/apps
    substituteInPlace $out/share/applications/xcpc.desktop --replace-fail \
      "$out/bin/" ""
    substituteInPlace $out/share/applications/xcpc.desktop --replace-fail \
      "$out/share/pixmaps/" ""
  '';

  meta = {
    description = "Portable Amstrad CPC 464/664/6128 emulator written in C";
    homepage = "https://www.xcpc-emulator.net";
    license = lib.licenses.gpl2Plus;
    maintainers = with lib.maintainers; [ iedame ];
    platforms = lib.platforms.linux;
    mainProgram = "xcpc";
  };
})
