{
  lib,
  stdenv,
  fetchurl,
  fetchpatch,
  pkg-config,
  cairo,
  harfbuzz,
  libintl,
  libthai,
  fribidi,
  gnome,
  gi-docgen,
  makeFontsConf,
  freefont_ttf,
  meson,
  ninja,
  glib,
  python3,
  docutils,
  x11Support ? !stdenv.hostPlatform.isDarwin,
  libxft,
  withIntrospection ?
    lib.meta.availableOn stdenv.hostPlatform gobject-introspection
    && stdenv.hostPlatform.emulatorAvailable buildPackages,
  buildPackages,
  gobject-introspection,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "pango";
  version = "1.57.1";

  outputs = [
    "bin"
    "out"
    "dev"
  ]
  ++ lib.optional withIntrospection "devdoc";

  src = fetchurl {
    url = "mirror://gnome/sources/pango/${lib.versions.majorMinor finalAttrs.version}/pango-${finalAttrs.version}.tar.xz";
    hash = "sha256-5l1tEXCA3Drut9i0s7UY9zg6oubPziMRfGI81iR2TC8=";
  };

  patches = [
    # Security issue: https://gitlab.gnome.org/GNOME/pango/-/work_items/901
    (fetchpatch {
      url = "https://gitlab.gnome.org/GNOME/pango/-/commit/25f693e31db033e7db3dc98206af016dfbafd383.patch";
      hash = "sha256-gokdkZU1CJ8i03KlBJXrafPyw8C1faaoJ3EZ0e5vzIU=";
    })
    # Security issue: https://gitlab.gnome.org/GNOME/pango/-/work_items/902
    (fetchpatch {
      url = "https://gitlab.gnome.org/GNOME/pango/-/commit/8aa2f8e92142841049f2b6a25f583674db119719.patch";
      hash = "sha256-xyQ7Nrs9aOuMTOLHm83aZXbJMP0gclc8gh0mOJBZTps=";
    })
  ];

  depsBuildBuild = [
    pkg-config
  ];

  nativeBuildInputs = [
    meson
    ninja
    glib # for glib-mkenum
    pkg-config
    python3
    docutils # for rst2man, rst2html5
  ]
  ++ lib.optionals withIntrospection [
    gi-docgen
    gobject-introspection
  ];

  buildInputs = [
    fribidi
    libthai
  ];

  propagatedBuildInputs = [
    cairo
    glib
    libintl
    harfbuzz
  ]
  ++ lib.optionals x11Support [
    libxft
  ];

  mesonFlags = [
    (lib.mesonBool "documentation" withIntrospection)
    (lib.mesonBool "man-pages" true)
    (lib.mesonEnable "introspection" withIntrospection)
    (lib.mesonEnable "xft" x11Support)
  ];

  # Fontconfig error: Cannot load default config file
  env.FONTCONFIG_FILE = makeFontsConf {
    fontDirectories = [ freefont_ttf ];
  };

  # Run-time dependency gi-docgen found: NO (tried pkgconfig and cmake)
  # it should be a build-time dep for build
  # TODO: send upstream
  postPatch = ''
    substituteInPlace docs/meson.build \
      --replace "'gi-docgen', req" "'gi-docgen', native:true, req"
  '';

  doCheck = false; # test-font: FAIL

  postFixup = ''
    # Cannot be in postInstall, otherwise _multioutDocs hook in preFixup will move right back.
    moveToOutput "share/doc" "$devdoc"
  '';

  passthru = {
    updateScript = gnome.updateScript {
      packageName = "pango";
      # 1.90 is alpha for API 2.
      freeze = "1.90.0";
    };
    tests = {
      pkg-config = testers.hasPkgConfigModules {
        package = finalAttrs.finalPackage;
      };
    };
  };

  meta = {
    description = "Library for laying out and rendering of text, with an emphasis on internationalization";

    longDescription = ''
      Pango is a library for laying out and rendering of text, with an
      emphasis on internationalization.  Pango can be used anywhere
      that text layout is needed, though most of the work on Pango so
      far has been done in the context of the GTK widget toolkit.
      Pango forms the core of text and font handling for GTK.
    '';

    homepage = "https://www.pango.org/";
    license = lib.licenses.lgpl2Plus;

    maintainers = with lib.maintainers; [ raskin ];
    teams = [ lib.teams.gnome ];
    platforms = lib.platforms.unix;

    pkgConfigModules = [
      "pango"
      "pangocairo"
      "pangofc"
      "pangoft2"
      "pangoot"
      "pangoxft"
    ];
  };
})
