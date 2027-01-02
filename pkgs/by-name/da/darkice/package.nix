{
  lib,
  stdenv,
  fetchFromGitHub,
  pkg-config,
  libjack2,
  alsa-lib,
  libpulseaudio,
  faac,
  lame,
  libogg,
  libopus,
  libvorbis,
  libsamplerate,
  autoreconfHook,
  versionCheckHook,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "darkice";
  version = "1.8";

  src = fetchFromGitHub {
    owner = "rafael2k";
    repo = "darkice";
    tag = "v${finalAttrs.version}";
    sha256 = "sha256-QOb77OcS+Nv0HeCAMBCtPJn1ynmx4PV3KOJUkE7Jr7o=";
  };
  sourceRoot = "source/darkice";

  nativeBuildInputs = [
    autoreconfHook
    pkg-config
  ];
  buildInputs = [
    libopus
    libvorbis
    libogg
    libpulseaudio
    alsa-lib
    libsamplerate
    libjack2
    lame
  ];

  # NOTE: Virtual overloading is used in interesting ways in upstream
  # suppressing this to get more meaningful output
  env.NIX_CFLAGS_COMPILE = "-Wno-overloaded-virtual";

  configureFlags = [
    "--with-faac-prefix=${faac}"
    "--with-lame-prefix=${lame.lib}"
  ];

  enableParallelBuilding = true;

  doCheck = true;

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  meta = {
    homepage = "http://darkice.org/";
    description = "Live audio streamer";
    license = lib.licenses.gpl3;
    mainProgram = "darkice";
    maintainers = with lib.maintainers; [
      ikervagyok
      l33tname
    ];
  };
})
