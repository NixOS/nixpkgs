{
  lib,
  stdenv,
  fetchFromGitHub,
  nix-update-script,
  ninja,
  cmake,
  desktopToDarwinBundle,
  fluidsynth,
  libsndfile,
  pkg-config,
  sdl3,
  soundfont-fluid,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "taradino";
  version = "20261220";

  src = fetchFromGitHub {
    owner = "fabiangreffrath";
    repo = "taradino";
    tag = finalAttrs.version;
    hash = "sha256-iuWSmc0i/qy0lNH2mevHbMNXARdWQwiN2wSWE/J6kls=";
  };

  postPatch = ''
    substituteInPlace rott/fluidmusic.c \
      --replace-fail "/usr/share/sounds/sf2" "${soundfont-fluid}/share/soundfonts"
  '';

  strictDeps = true;
  __structuredAttrs = true;
  nativeBuildInputs = [
    cmake
    ninja
    pkg-config
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [ desktopToDarwinBundle ];

  buildInputs = [
    fluidsynth
    libsndfile
    sdl3
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "SDL3 port of Rise of the Triad";
    mainProgram = "taradino";
    homepage = "https://github.com/fabiangreffrath/taradino";
    license = with lib.licenses; [ gpl2Plus ];
    maintainers = with lib.maintainers; [ marcin-serwin ];
    platforms = lib.platforms.all;
  };
})
