{
  SDL2,
  alsa-lib,
  cairo,
  celt,
  cmake,
  fetchFromGitHub,
  ffmpeg,
  glib,
  gsm,
  gst_all_1,
  gtk3,
  lib,
  libre,
  librem,
  libsndfile,
  libuuid,
  libv4l,
  libvpx,
  mpg123,
  openssl,
  pipewire,
  pkg-config,
  portaudio,
  spandsp3,
  speex,
  srtp,
  stdenv,
  zlib,
  dbusSupport ? true,
}:

stdenv.mkDerivation (finalAttrs: {
  version = "4.13.0";
  pname = "baresip";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "baresip";
    repo = "baresip";
    tag = "v${finalAttrs.version}";
    hash = "sha256-cwNlErJjG0XlvRHQ6v14/tttjBfsbS+iR0NxFKIlQhc=";
  };

  patches = [
    ./fix-modules-path.patch
  ];

  prePatch = ''
    substituteInPlace cmake/FindGTK3.cmake --replace-fail GTK3_CFLAGS_OTHER ""
    # Fix incorrect path joining in cmake
    # https://github.com/NixOS/nixpkgs/issues/144170
    substituteInPlace packaging/libbaresip.pc.in \
      --replace-fail 'libdir=''${prefix}/@CMAKE_INSTALL_LIBDIR@' \
                     'libdir=@CMAKE_INSTALL_FULL_LIBDIR@'
  '';

  nativeBuildInputs = [
    cmake
    pkg-config
  ]
  ++ lib.optional dbusSupport glib; # gdbus-codegen
  buildInputs = [
    SDL2
    alsa-lib
    cairo
    celt
    ffmpeg
    glib
    gsm
    gtk3
    libre
    librem
    libsndfile
    libuuid
    libv4l
    libvpx
    mpg123
    openssl
    pipewire
    portaudio
    spandsp3
    speex
    srtp
    zlib
  ]
  ++ (with gst_all_1; [
    gstreamer
    gst-libav
    gst-plugins-base
    gst-plugins-bad
    gst-plugins-good
  ]);

  cmakeFlags = [
    "-DCMAKE_SKIP_BUILD_RPATH=ON"
    "-Dre_DIR=${libre}/include/re"
    "-DGL_INCLUDE_DIRS=${lib.getDev glib}/include/glib-2.0"
    "-DGLIB_INCLUDE_DIRS=${glib.out}/lib/glib-2.0/include"
    "-DGST_INCLUDE_DIRS=${lib.getDev gst_all_1.gstreamer}/include/gstreamer-1.0"
    (lib.cmakeBool "CMAKE_DISABLE_FIND_PACKAGE_GIO" (!dbusSupport))
  ];

  makeFlags = [
    "PREFIX=$(out)"
    "CCACHE_DISABLE=1"
  ]
  ++ lib.optional (stdenv.cc.cc != null) "SYSROOT_ALT=${stdenv.cc.cc}"
  ++ lib.optional (stdenv.cc.libc != null) "SYSROOT=${stdenv.cc.libc}";

  enableParallelBuilding = true;

  env.NIX_CFLAGS_COMPILE = ''
    -I${librem}/include/rem -I${gsm}/include/gsm
    -DHAVE_INTTYPES_H -D__GLIBC__
    -D__need_timeval -D__need_timespec -D__need_time_t
  '';

  doInstallCheck = true;

  # CMake feature detection is prone to breakage between upgrades:
  # spot-check that the optional modules we care about were compiled
  installCheckPhase =
    let
      expectedModules = [
        "account"
        "alsa"
        "aubridge"
        "augain"
        "auconv"
        "aufile"
        "auresamp"
        "ausine"
        "avcodec"
        "avfilter"
        "avformat"
        "cons"
        "contact"
        "ctrl_tcp"
        "debug_cmd"
        "dtls_srtp"
        "echo"
        "evdev"
        "fakevideo"
        "g711"
        "g722"
        "gst"
        "gtk"
        "httpd"
        "httpreq"
        "ice"
        "in_band_dtmf"
        "l16"
        "menu"
        "mixausrc"
        "mixminus"
        "mwi"
        "natpmp"
        "netroam"
        "pcp"
        "pipewire"
        "plc"
        "portaudio"
        "presence"
        "rtcpsummary"
        "sdl"
        "selfview"
        "serreg"
        "snapshot"
        "sndfile"
        "srtp"
        "stdio"
        "stun"
        "swscale"
        "syslog"
        "turn"
        "uuid"
        "v4l2"
        "vidbridge"
        "vidinfo"
        "vp8"
        "vp9"
        "vumeter"
        "x11"
      ]
      ++ lib.optional dbusSupport "ctrl_dbus";
    in
    ''
      runHook preInstallCheck

      missing=0
      for module in ${lib.escapeShellArgs expectedModules}; do
        if [[ ! -f "$out/lib/baresip/modules/$module.so" ]]; then
          echo "Missing Baresip module: $module" >&2
          missing=1
        fi
      done

      if (( missing )); then
        exit 1
      fi

      runHook postInstallCheck
    '';

  meta = {
    description = "Modular SIP User-Agent with audio and video support";
    homepage = "https://github.com/baresip/baresip";
    maintainers = with lib.maintainers; [
      raskin
      rnhmjoj
    ];
    mainProgram = "baresip";
    license = lib.licenses.bsd3;
    platforms = lib.platforms.unix;
  };
})
