{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  pkg-config,
  SDL2,
  libx11,
  ncurses,
  nix-update-script,
  enableSDL ? true,
  enableGUI ? true,
  enableX11 ? stdenv.hostPlatform.isLinux,
  enableCurses ? true,
  enableTests ? true,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "hasciicam";
  version = "2.11.1";

  src = fetchFromGitHub {
    owner = "dyne";
    repo = "hasciicam";
    tag = "v${finalAttrs.version}";
    hash = "sha256-QFYWYr2s+d3qcgknnyFbvpL5K5ohI+yY+7dntfJQLZA=";
  };

  __structuredAttrs = true;
  strictDeps = true;

  nativeBuildInputs = [
    cmake
    pkg-config
  ];

  buildInputs =
    lib.optionals enableSDL [ SDL2 ]
    ++ lib.optionals enableX11 [ libx11 ]
    ++ lib.optionals enableCurses [ ncurses ];

  cmakeFlags = [
    (lib.cmakeBool "HASCIICAM_ENABLE_TESTS" enableTests)
    (lib.cmakeBool "HASCIICAM_ENABLE_SDL" enableSDL)
    (lib.cmakeBool "HASCIICAM_ENABLE_GUI" enableGUI)
    (lib.cmakeBool "HASCIICAM_ENABLE_X11" enableX11)
    (lib.cmakeBool "HASCIICAM_ENABLE_CURSES" enableCurses)
  ];

  doCheck = enableTests;

  postInstall = lib.optionalString (enableSDL || enableX11) ''
    install -Dm644 ../share/hasciicam.desktop -t $out/share/applications
    install -Dm644 ../share/hasciicam.png -t $out/share/icons/hicolor/64x64/apps
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "ASCII art webcam and video viewer";
    homepage = "https://github.com/dyne/hasciicam";
    changelog = "https://github.com/dyne/hasciicam/releases/tag/v${finalAttrs.version}";
    mainProgram = "hasciicam";
    platforms = lib.platforms.unix;
    license = lib.licenses.gpl2Plus;
    maintainers = with lib.maintainers; [ castorNova2 ];
  };
})
