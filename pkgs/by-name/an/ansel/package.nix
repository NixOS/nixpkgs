{
  bash,
  cmake,
  colord,
  colord-gtk,
  curl,
  dav1d,
  desktop-file-utils,
  exiftool,
  exiv2,
  fetchFromGitHub,
  glib,
  gmic,
  graphicsmagick,
  gtk3,
  icu,
  intltool,
  isocodes,
  jasper,
  json-glib,
  lcms,
  lensfun,
  lerc,
  lib,
  libaom,
  libavif,
  libdatrie,
  libde265,
  libepoxy,
  libffi,
  libgpg-error,
  libheif,
  libjpeg,
  libpsl,
  librsvg,
  libsecret,
  libselinux,
  libsepol,
  libsoup_3,
  libsysprof-capture,
  libthai,
  libwebp,
  libxdmcp,
  libxkbcommon,
  libxml2,
  libxtst,
  llvmPackages,
  openexr,
  openjpeg,
  osm-gps-map,
  pcre2,
  perlPackages,
  pkg-config,
  pugixml,
  python3Packages,
  rav1e,
  saxon,
  sqlite,
  stdenv,
  unstableGitUpdater,
  util-linux,
  wrapGAppsHook3,
  x265,
}:
stdenv.mkDerivation {
  pname = "ansel";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0-unstable-2026-12-01";
=======
<<<<<<< HEAD
  version = "0-unstable-2026-12-01";
=======
  version = "0-unstable-2026-12-12";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0-unstable-2026-12-12";
=======
  version = "0-unstable-2026-12-01";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "aurelienpierreeng";
    repo = "ansel";
<<<<<<< HEAD
<<<<<<< HEAD
    rev = "8178b1d02e6ccc03ee83144063942600902a4f41";
    hash = "sha256-CDVvsy/Nug7FNCJ1n9KHQJXVaoVzfzAnIp8zBmgRgz0=";
=======
<<<<<<< HEAD
    rev = "8178b1d02e6ccc03ee83144063942600902a4f41";
    hash = "sha256-CDVvsy/Nug7FNCJ1n9KHQJXVaoVzfzAnIp8zBmgRgz0=";
=======
    rev = "5113329b2425893764906e4680579de83d89bb37";
    hash = "sha256-1WZ3QLvoWW+X4Jk4Q9Ru0aWjr2nSO+yPHaL45r9+G7A=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    rev = "5113329b2425893764906e4680579de83d89bb37";
    hash = "sha256-1WZ3QLvoWW+X4Jk4Q9Ru0aWjr2nSO+yPHaL45r9+G7A=";
=======
    rev = "8178b1d02e6ccc03ee83144063942600902a4f41";
    hash = "sha256-CDVvsy/Nug7FNCJ1n9KHQJXVaoVzfzAnIp8zBmgRgz0=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    fetchSubmodules = true;
  };

  patches = [
    # don't use absolute paths to binary or icon - see https://github.com/NixOS/nixpkgs/issues/308324
    ./fix-desktop-file.patch
  ];

  strictDeps = true;

  nativeBuildInputs = [
    cmake
    desktop-file-utils
    exiftool
    intltool
    llvmPackages.llvm
    pkg-config
    perlPackages.perl
    python3Packages.jsonschema
    wrapGAppsHook3
    saxon
  ];

  buildInputs = [
    bash # for patchShebangs to patch scripts in share/ansel/tools/
    colord
    colord-gtk
    curl
    dav1d
    exiv2
    json-glib
    glib
    gmic
    graphicsmagick
    gtk3
    icu
    isocodes
    jasper
    lcms
    lensfun
    lerc
    libaom
    libavif
    libdatrie
    libde265
    libepoxy
    libffi
    libgpg-error
    libheif
    libjpeg
    libpsl
    librsvg
    libsecret
    libselinux
    libsepol
    libsoup_3
    libsysprof-capture
    libthai
    libwebp
    libxdmcp
    libxkbcommon
    libxml2
    libxtst
    openexr
    openjpeg
    osm-gps-map
    pcre2
    perlPackages.Po4a
    pugixml
    rav1e
    sqlite
    util-linux
    x265
  ];

  postPatch = ''
    substituteInPlace src/CMakeLists.txt \
      --replace-fail "target_include_directories(ansel_deps INTERFACE" "target_include_directories(ansel_deps INTERFACE ${glib.dev}/include/gio-unix-2.0/"
  '';

  preFixup = ''
    gappsWrapperArgs+=(
      --prefix LD_LIBRARY_PATH ":" "$out/lib/ansel"
    )
  '';
  cmakeFlags = [
    "-DBINARY_PACKAGE_BUILD=1"
  ];

  passthru.updateScript = unstableGitUpdater {
    # Tags inherited from Darktable, + a "nightly" 0.0.0 tag that new artefacts get attached to
    hardcodeZeroVersion = true;
  };

  meta = {
    description = "Darktable fork minus the bloat plus some design vision";
    homepage = "https://ansel.photos/";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ mBornand ];
    mainProgram = "ansel";
    platforms = lib.platforms.linux;
  };
}
