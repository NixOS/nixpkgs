{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  libGL,
  makeWrapper,
  sdl3,
  unstableGitUpdater,
}:

stdenv.mkDerivation {
  pname = "mighty-mike";
  version = "3.0.2-unstable-2025-12-07";

  src = fetchFromGitHub {
    owner = "jorio";
    repo = "MightyMike";
    rev = "fd98a629f7c795b20a6f79b8cf843d8a96a4ebbe";
    hash = "sha256-ITtKmxZA0i+4xk/Ux1cZtwLRIBjwwBxq259SomDgtzY=";
    fetchSubmodules = true;
  };

  nativeBuildInputs = [
    cmake
    makeWrapper
  ];

  buildInputs = [
    libGL
    sdl3
  ];

  strictDeps = true;

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/share/MightyMike"
    mv Data ReadMe.txt "$out/share/MightyMike/"

    install -Dm755 {.,$out/bin}/MightyMike
    wrapProgram $out/bin/MightyMike --chdir "$out/share/MightyMike"

    install -Dm644 $src/packaging/io.jor.mightymike.desktop $out/share/applications/mightymike.desktop
    install -Dm644 $src/packaging/io.jor.mightymike.png -t $out/share/icons/hicolor/512x512/apps
    runHook postInstall
  '';

  passthru.updateScript = unstableGitUpdater { tagPrefix = "v"; };

  meta = {
    description = "Port of Mighty Mike, a 1995 Macintosh game by Pangea Software, for modern operating systems";
    longDescription = ''
      This is Pangea Software's Mighty Mike updated to run on modern systems.
      Set in a toy store, this top-down action game is a staple of 90's Macintosh games.
      It was initially published in 1995 under the name Power Pete.
    '';
    homepage = "https://jorio.itch.io/mightymike";
    license = lib.licenses.cc-by-nc-sa-40;
    mainProgram = "MightyMike";
    maintainers = with lib.maintainers; [
      iedame
      nateeag
    ];
    platforms = lib.platforms.linux;
  };
}
