{
  lib,
  stdenv,
  fetchFromGitHub,
  qt6,
  cmake,
  extraPackages ? [
    python3
    deno
    ffmpeg
    yt-dlp
    gallery-dl
    you-get
    svtplay-dl
    aria2
    wget2
  ],
  python3,
  deno,
  ffmpeg,
  yt-dlp,
  gallery-dl,
  you-get,
  svtplay-dl,
  aria2,
  wget2,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "media-downloader";
  version = "5.6.8";

  src = fetchFromGitHub {
    owner = "mhogomchungu";
    repo = "media-downloader";
    rev = finalAttrs.version;
    hash = "sha256-IgA+RZp20GXAboNJrJPPKIZvSMEl7Zf1EJ8aIroU9Vo=";
  };

  postPatch = ''
    substituteInPlace src/settings.cpp \
      --replace-fail 'return this->getOption( "UseSystemEngine",false ) ;' \
                     'return this->getOption( "UseSystemEngine",true ) ;'
  '';

  nativeBuildInputs = [
    cmake
    qt6.wrapQtAppsHook
  ];

  buildInputs = [
    qt6.qtbase
    qt6.qtwayland
  ];

  qtWrapperArgs = [
    "--prefix"
    "PATH"
    ":"
    (lib.makeBinPath extraPackages)
  ];

  # CMake installs the metainfo only for Flatpak builds (`BUILD_FLATPAK`)
  postInstall = ''
    install -Dm644 ../src/flatpak/io.github.mhogomchungu.media-downloader.metainfo.xml -t $out/share/metainfo
  '';

  meta = {
    description = "Qt/C++ GUI front end for yt-dlp and others";
    longDescription = ''
      Media Downloader is a GUI front end to yt-dlp, youtube-dl, gallery-dl,
      lux, you-get, svtplay-dl, aria2c, wget and safari books.

      Read https://github.com/mhogomchungu/media-downloader/wiki/Extensions
      for further information. Note that adding these packages to extraPackages
      doesn't work, because the author doesn't intend to support custom
      installation of them. These packages will be downloaded from original
      source when executing the application for the first time.
    '';
    homepage = "https://github.com/mhogomchungu/media-downloader";
    license = lib.licenses.gpl2Plus;
    maintainers = with lib.maintainers; [
      zendo
      aleksana
    ];
    platforms = lib.platforms.linux;
    mainProgram = "media-downloader";
  };
})
