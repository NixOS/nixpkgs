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
  pname = "nanosaur";
  version = "1.4.4-unstable-2026-04-27";

  src = fetchFromGitHub {
    owner = "jorio";
    repo = "nanosaur";
    rev = "29c451b8cedd2febaf0d0d6b09b678e08d42c926";
    hash = "sha256-TbbqGF8CNI9bXr7mBZu6H4DigS2EtO66MuRtbDdxl0s=";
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
    mkdir -p "$out/share/Nanosaur"
    mv Data ReadMe.txt "$out/share/Nanosaur/"
    install -Dm755 {.,$out/bin}/Nanosaur
    wrapProgram $out/bin/Nanosaur --chdir "$out/share/Nanosaur"
    install -Dm644 $src/packaging/io.jor.nanosaur.desktop $out/share/applications/nanosaur.desktop
    install -Dm644 $src/packaging/io.jor.nanosaur.png -t $out/share/icons/hicolor/512x512/apps
    install -Dm644 $src/packaging/io.jor.nanosaur.appdata.xml -t $out/share/metainfo
    runHook postInstall
  '';

  passthru.updateScript = unstableGitUpdater { tagPrefix = "v"; };

  meta = {
    description = "Port of Nanosaur, a 1998 Macintosh game by Pangea Software, for modern operating systems";
    longDescription = ''
      Nanosaur is a 1998 Macintosh game by Pangea Software.
      In it, you’re a cybernetic dinosaur from the future who’s sent back in time 20 minutes before a giant asteroid hits the Earth.
      And you get to shoot at T-Rexes with nukes.
    '';
    homepage = "https://github.com/jorio/Nanosaur";
    license = lib.licenses.cc-by-sa-40;
    mainProgram = "Nanosaur";
    maintainers = with lib.maintainers; [
      iedame
      lux
    ];
    platforms = lib.platforms.linux;
  };
}
