{
  lib,
  stdenv,
  fetchFromGitHub,
  appstream,
  biblesync,
  cmake,
  desktop-file-utils,
  docbook2x,
  docbook_xml_dtd_412,
  glib,
  icu,
  intltool,
  itstool,
  libuuid,
  libxslt,
  minizip,
  pkg-config,
  speechd-minimal,
  sqlite,
  sword,
  webkitgtk_4_1,
  wrapGAppsHook3,
  yelp-tools,
  zip,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "xiphos";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "4.5.0";
=======
<<<<<<< HEAD
  version = "4.5.0";
=======
  version = "4.5.1";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "4.5.1";
=======
  version = "4.5.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "crosswire";
    repo = "xiphos";
    tag = finalAttrs.version;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-yZEdyjFcWchUOXqU94BC6KAcZRbVUkOEqe2umCnuq2E=";
=======
<<<<<<< HEAD
    hash = "sha256-yZEdyjFcWchUOXqU94BC6KAcZRbVUkOEqe2umCnuq2E=";
=======
    hash = "sha256-1k9h2QfptMdGzUmh2EkBaEVlP0/1+UJdSKy/AliQ8Tg=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-1k9h2QfptMdGzUmh2EkBaEVlP0/1+UJdSKy/AliQ8Tg=";
=======
    hash = "sha256-yZEdyjFcWchUOXqU94BC6KAcZRbVUkOEqe2umCnuq2E=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  nativeBuildInputs = [
    appstream
    cmake
    desktop-file-utils # for desktop-file-validate
    docbook2x
    docbook_xml_dtd_412
    intltool
    itstool
    libxslt
    pkg-config
    wrapGAppsHook3
    yelp-tools # for yelp-build
    zip # for building help epubs
  ];

  buildInputs = [
    biblesync
    glib
    icu
    libuuid
    minizip
    speechd-minimal
    sqlite
    sword
    webkitgtk_4_1
  ];

  cmakeFlags = [
    "-DGTKTVEDITOR=ON"
  ];

  preConfigure = ''
    # The build script won't continue without the version saved locally.
    echo "${finalAttrs.version}" > cmake/source_version.txt

    export SWORD_HOME=${sword};
  '';

  meta = {
    description = "GTK Bible study tool";
    longDescription = ''
      Xiphos (formerly known as GnomeSword) is a Bible study tool
      written for Linux, UNIX, and Windows using GTK, offering a rich
      and featureful environment for reading, study, and research using
      modules from The SWORD Project and elsewhere.
    '';
    homepage = "https://www.xiphos.org/";
    license = lib.licenses.gpl2Plus;
    maintainers = with lib.maintainers; [ mBornand ];
    platforms = lib.platforms.linux;
  };
})
