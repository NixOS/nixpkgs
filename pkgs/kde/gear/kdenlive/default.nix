{
  mkKdeDerivation,
  replaceVars,
  mlt,
  glaxnimate,
  ffmpeg-full,
  ffmpegthumbs,
  pkg-config,
  shared-mime-info,
  qtsvg,
  qtmultimedia,
  qtnetworkauth,
  kddockwidgets,
  qqc2-desktop-style,
  libv4l,
  kio-extras,
  opentimelineio,
  frei0r,
  qtimageformats,
  fetchpatch,
}:
mkKdeDerivation {
  pname = "kdenlive";

  patches = [
    (replaceVars ./dependency-paths.patch {
      inherit mlt glaxnimate;
      ffmpeg = ffmpeg-full;
    })

    # Restore change from 26.08 that allows skipping qmllint
    # FIXME: why did it disappear?
    (fetchpatch {
      url = "https://invent.kde.org/multimedia/kdenlive/-/commit/ef54398259f2af1d29095a798cab48ca4c52f141.diff";
      hash = "sha256-/h7LfMBackdbWPNc10Baaa1gWg2LjnHfMwal26AVTtU=";
    })

    # Backport fix for startup crash under some conditions
    (fetchpatch {
      url = "https://invent.kde.org/multimedia/kdenlive/-/commit/556515edf3fabf57e7d4c292228454f8749b161d.diff";
      hash = "sha256-gtCNFLJDpEBuHBnHE+nI4OBPtulh7QGy/BD07aiqrng=";
    })
  ];

  extraCmakeFlags = [
    "-DFETCH_OTIO=0"
    # breaks because our QML import paths are not set up at build time
    "-DBUILD_RUN_QMLLINT=0"
  ];

  extraNativeBuildInputs = [
    pkg-config
    shared-mime-info
  ];

  extraBuildInputs = [
    qtsvg
    qtmultimedia
    qtnetworkauth
    qtimageformats # UI uses webp images

    kddockwidgets
    qqc2-desktop-style
    kio-extras

    ffmpeg-full
    ffmpegthumbs
    libv4l
    mlt
    opentimelineio
  ];

  qtWrapperArgs = [
    "--set"
    "FREI0R_PATH"
    "${frei0r}/lib/frei0r-1"
  ];

  meta.mainProgram = "kdenlive";
}
