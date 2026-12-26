{
  config,
  lib,
  stdenv,
  fetchFromCodeberg,
  autoreconfHook,
  autoconf-archive,
  pkg-config,
  enableReplace ? true,
  enableAMR ? true,
  opencore-amr,
  enableAlsa ? true,
  alsa-lib,
  enableFLAC ? true,
  flac,
  enableFFTW ? true,
  fftw,
  enableLadspa ? stdenv.hostPlatform.isLinux,
  ladspa-sdk,
  enableLame ? config.sox.enableLame or false,
  lame,
  enableLibao ? true,
  libao,
  enableLibid3tag ? true,
  libid3tag,
  enableLibmad ? true,
  libmad,
  enableLibogg ? true,
  libogg,
  libvorbis,
  enableLibpulseaudio ?
    stdenv.hostPlatform.isLinux && lib.meta.availableOn stdenv.hostPlatform libpulseaudio,
  libpulseaudio,
  enableLibsndfile ? true,
  libsndfile,
  enableOpusfile ? true,
  opusfile,
  enablePNG ? true,
  libpng,
  enableSpeex ? true,
  speex,
  speexdsp,
  enableTwolame ? config.sox.enableTwolame or false,
  twolame,
  enableWavpack ? true,
  wavpack,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "sox";
  version = "14.9.0.1";

  src = fetchFromCodeberg {
    owner = "sox_ng";
    repo = "sox_ng";
    tag = "sox_ng-${finalAttrs.version}";
    hash = "sha256-E7OkpCMz8O8tTwXYhWG978qpeyPcr9oom/MZqGZDbFM=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  outputs = [
    "out"
    "dev"
    "lib"
    "man"
  ];

  nativeBuildInputs = [
    autoreconfHook
    autoconf-archive
    pkg-config
  ];

  buildInputs =
    lib.optional (enableAlsa && stdenv.hostPlatform.isLinux) alsa-lib
    ++ lib.optional enableAMR opencore-amr
    ++ lib.optional enableFLAC flac
    ++ lib.optional enableFFTW fftw
    ++ lib.optional enableLadspa ladspa-sdk
    ++ lib.optional enableLame lame
    ++ lib.optional enableLibao libao
    ++ lib.optional enableLibid3tag libid3tag
    ++ lib.optional enableLibmad libmad
    ++ lib.optional enableLibpulseaudio libpulseaudio
    ++ lib.optional enableLibsndfile libsndfile
    ++ lib.optional enableOpusfile opusfile
    ++ lib.optional enablePNG libpng
    ++ lib.optional enableTwolame twolame
    ++ lib.optional enableWavpack wavpack
    ++ lib.optionals enableLibogg [
      libogg
      libvorbis
    ]
    ++ lib.optionals enableSpeex [
      speex
      speexdsp
    ];

  configureFlags = [
    (lib.enableFeature enableReplace "replace")
  ];

  enableParallelBuilding = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Another Swiss Army Knife of sound processing utilities";
    homepage = "https://codeberg.org/sox_ng/sox_ng";
    maintainers = with lib.maintainers; [ fpletz ];
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.unix;
    mainProgram = "sox";
  };
})
