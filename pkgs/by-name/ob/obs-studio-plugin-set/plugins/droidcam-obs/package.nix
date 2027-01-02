{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchpatch,
  obs-studio,
  ffmpeg,
  libjpeg,
  libimobiledevice,
  libusbmuxd,
  libplist,
  pkg-config,
  nix-update-script,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "droidcam-obs";
  version = "2.5.2";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "dev47apps";
    repo = "droidcam-obs-plugin";
    tag = finalAttrs.version;
    hash = "sha256-1Ozr3JhwjAiwKA+VNzbbFIexBUV7eUgM7odHnb0coE4=";
  };

  patches = [
    # Fix build: "'TCP_NODELAY' was not declared in this scope"
    # Remove when updating past 2.5.2
    (fetchpatch {
      name = "add-missing-netinet-tcp-include.patch";
      url = "https://github.com/dev47apps/droidcam-obs-plugin/commit/ed7128ec27a620f927b06c60f540fcaf643fb10e.patch";
      hash = "sha256-jJ5irOB/IccmDaCl6ggvRJTfilngwW73HHix897rVGY=";
    })
  ];

  preBuild = ''
    mkdir ./build
  '';

  buildInputs = [
    libjpeg
    libimobiledevice
    libusbmuxd
    libplist
    obs-studio
    ffmpeg
  ];

  nativeBuildInputs = [
    pkg-config
  ];

  # Flag reference in regard to:
  # https://github.com/dev47apps/droidcam-obs-plugin/blob/master/linux/linux.mk
  makeFlags = [
    "LIBOBS_INCLUDES=${obs-studio}/include/obs"
    "FFMPEG_INCLUDES=${lib.getLib ffmpeg}"
    "LIBUSBMUXD=libusbmuxd-2.0"
    "LIBIMOBILEDEV=libimobiledevice-1.0"
  ];

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/obs/obs-plugins/droidcam-obs
    mkdir -p $out/lib/obs-plugins
    cp build/droidcam-obs.so $out/lib/obs-plugins
    cp -R ./data/locale $out/share/obs/obs-plugins/droidcam-obs/locale

    runHook postInstall
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "DroidCam OBS";
    homepage = "https://github.com/dev47apps/droidcam-obs-plugin";
    license = lib.licenses.gpl2Plus;
    maintainers = with lib.maintainers; [
      NotAShelf
      mistyttm
    ];
    platforms = lib.platforms.linux;
  };
})
