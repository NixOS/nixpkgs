{
  stdenv,
  fetchurl,
  carla,
  cmake,
  dbus,
  fftwFloat,
  file,
  freetype,
  jansson,
  lib,
  libGL,
  libx11,
  libxcursor,
  libxext,
  libxrandr,
  libarchive,
  libjack2,
  liblo,
  libsamplerate,
  libsndfile,
  makeWrapper,
  pkg-config,
  python3,
  speexdsp,
  libglvnd,
  SDL2,
  alsa-lib,
  libpulseaudio,
  headless ? false,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "cardinal";
  version = "26.02";

  src = fetchurl {
    url = "https://github.com/DISTRHO/Cardinal/releases/download/${finalAttrs.version}/cardinal+deps-${finalAttrs.version}.tar.xz";
    hash = "sha256-4xjRCYN6Y7YtFc4gCd8F7CQxB02PLZQ6DN59rZVPYh0=";
  };

  prePatch = ''
    patchShebangs ./dpf/utils/generate-ttl.sh

    substituteInPlace plugins/Cardinal/src/Carla.cpp \
      --replace-fail "/usr/lib/carla" "${carla}/bin" \
      --replace-fail "/usr/share/carla/resources" "${carla}/share"

    substituteInPlace plugins/Cardinal/src/Ildaeil.cpp \
      --replace-fail "/usr/lib/carla" "${carla}/bin" \
      --replace-fail "/usr/share/carla/resources" "${carla}/share"
  '';

  dontUseCmakeConfigure = true;
  enableParallelBuilding = true;
  strictDeps = true;

  nativeBuildInputs = [
    cmake
    file
    pkg-config
    makeWrapper
    python3
  ];

  buildInputs = [
    dbus
    fftwFloat
    freetype
    jansson
    libGL
    libx11
    libxcursor
    libxext
    libxrandr
    libarchive
    liblo
    libsamplerate
    libsndfile
    speexdsp
    libglvnd
    SDL2
    alsa-lib
    libpulseaudio
  ];

  hardeningDisable = [ "format" ];
  makeFlags = [
    "SYSDEPS=true"
    "PREFIX=$(out)"
  ]
  ++ lib.optional (stdenv.hostPlatform != stdenv.buildPlatform) "CROSS_COMPILING=true"
  ++ lib.optional headless "HEADLESS=true";

  postInstall = ''
    for bin in Cardinal CardinalMini CardinalNative; do
    wrapProgram $out/bin/$bin \
      --suffix LD_LIBRARY_PATH : ${lib.makeLibraryPath [ libjack2 ]}
    done
  '';

  meta = {
    description = "Plugin wrapper around VCV Rack";
    homepage = "https://github.com/DISTRHO/cardinal";
    license = lib.licenses.gpl3;
    maintainers = with lib.maintainers; [
      magnetophon
      PowerUser64
    ];
    mainProgram = "Cardinal";
    platforms = lib.platforms.linux;
  };
})
