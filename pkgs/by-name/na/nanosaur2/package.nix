{
  lib,
  stdenv,
  fetchFromGitHub,
  sdl3,
  libGL,
  cmake,
  makeWrapper,
  unstableGitUpdater,
}:

stdenv.mkDerivation {
  pname = "nanosaur2";
  version = "2.1.0-unstable-2025-12-07";

  src = fetchFromGitHub {
    owner = "jorio";
    repo = "nanosaur2";
    rev = "56cac5bc849a8eb90b3fa84e3826b2cadc1d4855";
    hash = "sha256-9ZPM+Sz5vZE95yD7RPlZlIIFO8juWPTOwAU6W3LUVZs=";
    fetchSubmodules = true;
  };

  nativeBuildInputs = [
    cmake
    makeWrapper
  ];
  buildInputs = [
    sdl3
    libGL
  ];

  installPhase = ''
    runHook preInstall
    mkdir -p "$out/bin"
    mkdir -p "$out/share/Nanosaur2"
    mv Data ReadMe.txt "$out/share/Nanosaur2/"
    install -Dm755 {.,$out/bin}/Nanosaur2
    wrapProgram $out/bin/Nanosaur2 --chdir "$out/share/Nanosaur2"
    install -Dm644 $src/packaging/io.jor.nanosaur2.desktop $out/share/applications/nanosaur2.desktop
    install -Dm644 $src/packaging/io.jor.nanosaur2.png -t $out/share/icons/hicolor/256x256/apps
    install -Dm644 $src/packaging/io.jor.nanosaur2.appdata.xml -t $out/share/metainfo
    runHook postInstall
  '';

  passthru.updateScript = unstableGitUpdater { tagPrefix = "v"; };

  meta = {
    description = "Port of Nanosaur2, a 2004 Macintosh game by Pangea Software, for modern operating systems";
    longDescription = ''
      Nanosaur is a 2004 Macintosh game by Pangea Software.

      Is a continuation of the original Nanosaur storyline, only this time you get to fly a pterodactyl who’s loaded with hi-tech weaponry.
    '';
    homepage = "https://github.com/jorio/Nanosaur2";
    license = lib.licenses.cc-by-sa-40;
    mainProgram = "Nanosaur2";
    maintainers = with lib.maintainers; [
      iedame
      lux
    ];
    platforms = lib.platforms.linux;
  };
}
