{
  lib,
  stdenv,
  fetchurl,
  testers,
  zlib,
  pkg-config,
  mpg123,
  libogg,
  libvorbis,
  portaudio,
  libsndfile,
  flac,
  usePulseAudio ? stdenv.hostPlatform.isLinux,
  libpulseaudio,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libopenmpt";
  version = "0.8.10";

  outputs = [
    "out"
    "dev"
    "bin"
  ];

  src = fetchurl {
    url = "https://lib.openmpt.org/files/libopenmpt/src/libopenmpt-${finalAttrs.version}+release.autotools.tar.gz";
    hash = "sha256-l20lkojEDNKFdx930J7/PQJRRRHVZ37Pz7U75QEzF+I=";
  };

  enableParallelBuilding = true;

  nativeBuildInputs = [
    pkg-config
  ];

  buildInputs = [
    zlib
    mpg123
    libogg
    libvorbis
    portaudio
    libsndfile
    flac
  ]
  ++ lib.optionals usePulseAudio [
    libpulseaudio
  ];

  strictDeps = true;

  configureFlags = [
    (lib.strings.withFeature usePulseAudio "pulseaudio")
  ];

  doCheck = stdenv.buildPlatform.canExecute stdenv.hostPlatform;

  postFixup = ''
    moveToOutput share/doc $dev
  '';

  passthru = {
    tests.pkg-config = testers.hasPkgConfigModules {
      package = finalAttrs.finalPackage;
      versionCheck = true;
      version = "${finalAttrs.version}+release.autotools";
    };
    updateScript = ./update.sh;
  };

  __structuredAttrs = true;

  meta = {
    description = "Cross-platform C++ and C library to decode tracked music files into a raw PCM audio stream";
    mainProgram = "openmpt123";
    longDescription = ''
      libopenmpt is a cross-platform C++ and C library to decode tracked music files (modules) into a raw PCM audio stream.
      openmpt123 is a cross-platform command-line or terminal based module file player.
      libopenmpt is based on the player code of the OpenMPT project.
    '';
    homepage = "https://lib.openmpt.org/libopenmpt/";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ OPNA2608 ];
    platforms = lib.platforms.unix;
    pkgConfigModules = [ "libopenmpt" ];
  };
})
