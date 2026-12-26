{
  lib,
  fetchFromGitHub,
  cmake,
  meson,
  ninja,
  wrapGAppsHook4,
  appstream,
  blueprint-compiler,
  desktop-file-utils,
  gettext,
  glib,
  gtk4,
  libadwaita,
  mpv-unwrapped,
  libGL,
  pkg-config,
  python3Packages,
  yt-dlp,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "cine";
  version = "1.9.3";
  pyproject = false;

  src = fetchFromGitHub {
    owner = "diegopvlk";
    repo = "Cine";
    tag = "v${finalAttrs.version}";
    hash = "sha256-fzazeCQAK3LwhZwGlY3CwXMh6iSOyxdJ9Qsd1jh9x1g=";
    fetchSubmodules = true;
  };

  dontWrapGApps = true;

  nativeBuildInputs = [
    meson
    ninja
    cmake
    pkg-config
    wrapGAppsHook4
    blueprint-compiler
    desktop-file-utils
    appstream
  ];

  buildInputs = [
    gettext
    glib
    gtk4
    libadwaita
  ];

  dependencies = with python3Packages; [
    pygobject3
    mpv
    pillow
  ];

  preFixup = ''
      makeWrapperArgs+=("''${gappsWrapperArgs[@]}")
      makeWrapperArgs+=(--prefix LD_LIBRARY_PATH : ${
        lib.makeLibraryPath [
          mpv-unwrapped
          libGL
        ]
      }
      --prefix PATH : ${lib.makeBinPath [ yt-dlp ]}
    )
  '';

  meta = {
    description = "Video Player for Linux";
    homepage = "https://github.com/diegopvlk/Cine";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ pancaek ];
    mainProgram = "cine";
    platforms = lib.platforms.linux;
  };
})
