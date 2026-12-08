{
  lib,
  stdenv,
  fetchgit,
  callPackage,
  gitUpdater,
  _experimental-update-script-combinators,

  wafHook,
  wrapGAppsHook3,
  python3,
  gitMinimal,
  pkg-config,
  boost,
  curl,
  icu,
  libsamplerate,
  glib,
  libzip,
  bzip2,
  fontconfig,
  pangomm_1_4,
  libxmlxx,
  libssh,
  xmlsec,
  xercesc,
  ffmpeg-headless,
  fmt,
  nettle_4,
  libjpeg,
  sqlite,
  wxwidgets_3_2,
  rtaudio,
  libGL,
  libGLU,
  libsndfile,
  libtool,
  libharu,
  openssl,
  nlohmann_json,
}:
let
  libcxml = callPackage ./libcxml.nix { };
  leqm-nrt = callPackage ./leqm-nrt.nix { };
  asdcplib = callPackage ./asdcplib.nix { };
  libttf = callPackage ./libttf.nix { };
  libsub = callPackage ./libsub.nix { };
  libdcp = callPackage ./libdcp.nix { inherit libcxml asdcplib; };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "dcpomatic";
  version = "2.18.53";

  src = fetchgit {
    url = "https://git.carlh.net/git/dcpomatic";
    tag = "v${finalAttrs.version}";
    hash = "sha256-G+Rtun4Yd6rXa5XACl1WU54D5RMcIBNWgTYZeiV4cTI=";
  };

  nativeBuildInputs = [
    wafHook
    python3
    gitMinimal
    pkg-config
    fontconfig
    wrapGAppsHook3
    wxwidgets_3_2
  ];

  buildInputs = [
    boost
    curl
    icu
    libsamplerate
    glib
    libzip
    bzip2
    pangomm_1_4
    leqm-nrt
    libttf
    libcxml
    libxmlxx
    libssh
    libdcp
    xmlsec
    xercesc
    ffmpeg-headless
    fmt
    libsub
    nettle_4
    libjpeg
    sqlite
    wxwidgets_3_2
    rtaudio
    libGL
    libGLU
    libsndfile
    libtool
    libharu
    openssl
    nlohmann_json
  ];

  postInstall = ''
    ln -s ${openssl}/bin/openssl $out/bin/dcpomatic2_openssl
    ln -s ${libdcp}/share/libdcp $out/share/libdcp
  '';

  passthru = {
    inherit
      libcxml
      asdcplib
      leqm-nrt
      libttf
      libsub
      libdcp
      ;

    updateScript = _experimental-update-script-combinators.sequence [
      (
        (gitUpdater {
          attrPath = "dcpomatic";
          rev-prefix = "v";
          # 2.19.x is a pre-release
          ignoredVersions = "^2\\.19\\.";
        })
        // {
          supportedFeatures = [ ];
        }
      )
      libcxml.updateScript
      asdcplib.updateScript
      leqm-nrt.updateScript
      libttf.updateScript
      libsub.updateScript
      libdcp.updateScript
    ];
  };

  __structuredAttrs = true;
  strictDeps = true;

  meta = {
    description = "Convert video, audio and subtitles into DCP";
    homepage = "https://dcpomatic.com/";
    downloadPage = "https://git.carlh.net/cgit/dcpomatic";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [ logn ];
  };
})
