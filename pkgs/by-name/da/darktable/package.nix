{
  lib,
  stdenv,
  fetchurl,
  withAi ? false,
  withWayland ? stdenv.hostPlatform.isLinux,

  # nativeBuildInputs
  cmake,
  desktop-file-utils,
  intltool,
  llvmPackages,
  ninja,
  perl,
  pkg-config,
  wrapGAppsHook3,
  # Linux only
  wayland-scanner,

  # buildInputs
  SDL2,
  curl,
  exiv2,
  glib,
  gmic,
  graphicsmagick,
  gtk3,
  icu,
  isocodes,
  jasper,
  json-glib,
  lcms2,
  lensfun,
  libarchive,
  libavif,
  libgphoto2,
  libheif,
  libjpeg_turbo,
  libjxl,
  libpng,
  libraw,
  librsvg,
  libsecret,
  libtiff,
  libwebp,
  libxml2,
  libxslt,
  lua5_4,
  onnxruntime,
  openexr,
  openjpeg,
  osm-gps-map,
  portmidi,
  potrace,
  pugixml,
  sqlite,
  # Linux only
  colord,
  colord-gtk,
  libsepol,
  ocl-icd,
  # Darwin only
  apple-sdk_15,
  darwinMinVersionHook,
  gtk-mac-integration,

  versionCheckHook,
  gitUpdater,
}:
let
  pugixml-shared = pugixml.override { shared = true; };
in
stdenv.mkDerivation (finalAttrs: {
  version = "5.8.0";
  pname = "darktable";
  strictDeps = true;
  __structuredAttrs = true;

  src = fetchurl {
    url = "https://github.com/darktable-org/darktable/releases/download/release-${finalAttrs.version}/darktable-${finalAttrs.version}.tar.xz";
    hash = "sha256-nZfPPDrfJg79ccx5zqmsBmxtg5XpZ+umTM8goOMnMa8=";
  };

  nativeBuildInputs = [
    cmake
    desktop-file-utils
    intltool
    libxslt # xsltproc, used by tools/generate_styles_string.sh
    llvmPackages.llvm
    ninja
    perl
    pkg-config
    wrapGAppsHook3
  ]
  ++ lib.optionals withWayland [
    wayland-scanner
  ];

  buildInputs = [
    SDL2
    curl
    exiv2
    glib
    gmic
    graphicsmagick
    gtk3
    icu
    isocodes
    jasper
    json-glib
    lcms2
    lensfun
    libarchive
    libavif
    libgphoto2
    libheif
    libjpeg_turbo
    libjxl
    libpng
    libraw
    librsvg
    libsecret
    libtiff
    libwebp
    libxml2
    lua5_4
    openexr
    openjpeg
    osm-gps-map
    portmidi
    potrace
    pugixml-shared
    sqlite
  ]
  ++ lib.optionals withAi [
    onnxruntime
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    colord
    colord-gtk
    libsepol
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    (darwinMinVersionHook "15.0")
    apple-sdk_15
    gtk-mac-integration
  ]
  ++ lib.optional stdenv.cc.isClang llvmPackages.openmp;

  cmakeFlags = [
    # Prevents architecture-specific optimizations.
    (lib.cmakeBool "BINARY_PACKAGE_BUILD" true)
    (lib.cmakeFeature "RAWSPEED_MARCH" "-mtune=generic")
    # Ensure we always use nixpkgs' versions of libraw and lua
    (lib.cmakeBool "DONT_USE_INTERNAL_LIBRAW" true)
    (lib.cmakeBool "DONT_USE_INTERNAL_LUA" true)
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    (lib.cmakeBool "USE_WAYLAND" withWayland)
  ]
  ++ lib.optionals withAi [
    (lib.cmakeBool "USE_AI" true)
    (lib.cmakeBool "ONNXRUNTIME_OFFLINE" true)
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    (lib.cmakeBool "USE_COLORD" false)
    (lib.cmakeBool "USE_KWALLET" false)
  ];

  # darktable changed its rpath handling in commit
  # 83c70b876af6484506901e6b381304ae0d073d3c and as a result the
  # binaries can't find libdarktable.so, so change LD_LIBRARY_PATH in
  # the wrappers:
  preFixup =
    let
      libPathEnvVar = if stdenv.hostPlatform.isDarwin then "DYLD_LIBRARY_PATH" else "LD_LIBRARY_PATH";
      libPathPrefix =
        "$out/lib/darktable"
        + lib.optionalString (withAi && stdenv.hostPlatform.isLinux) ":${lib.getLib onnxruntime}/lib"
        + lib.optionalString stdenv.hostPlatform.isLinux ":${ocl-icd}/lib";
    in
    ''
      for f in $out/share/darktable/kernels/*.cl; do
        sed -r "s|#include \"(.*)\"|#include \"$out/share/darktable/kernels/\1\"|g" -i "$f"
      done

      gappsWrapperArgs+=(
        --prefix ${libPathEnvVar} ":" "${libPathPrefix}"
      )
    '';

  postPatch = ''
    patchShebangs ./tools/generate_styles_string.sh
  '';

  # darktable hangs in versionCheckHook on darwin for an unknown reason, use darktable-cli instead
  # (possibly related to accessing /var/empty/.config/darktable, but writableTmpDirAsHomeHook did not help as of v5.6.2
  doInstallCheck = !stdenv.hostPlatform.isDarwin;
  nativeInstallCheckInputs = [
    versionCheckHook
  ];

  passthru.updateScript = gitUpdater {
    rev-prefix = "release-";
    odd-unstable = true;
    url = "https://github.com/darktable-org/darktable.git";
  };

  meta = {
    description = "Virtual lighttable and darkroom for photographers";
    homepage = "https://www.darktable.org";
    changelog = "https://github.com/darktable-org/darktable/releases/tag/release-${finalAttrs.version}";
    mainProgram = "darktable";
    license = lib.licenses.gpl3Plus;
    platforms = with lib.platforms; linux ++ darwin;
    maintainers = with lib.maintainers; [
      flosse
      mrVanDalo
      freyacodes
    ];
  };
})
