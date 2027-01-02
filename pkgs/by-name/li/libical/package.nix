{
  lib,
  stdenv,
  fetchFromGitHub,
  pkgsBuildBuild,
  cmake,
  glib,
  icu,
  libxml2,
  ninja,
  perl,
  pkg-config,
  libical,
  python3,
  tzdata,
  fixDarwinDylibNames,
  withIntrospection ?
    lib.meta.availableOn stdenv.hostPlatform gobject-introspection
    && !stdenv.hostPlatform.isStatic
    && stdenv.hostPlatform.emulatorAvailable buildPackages,
  buildPackages,
  gobject-introspection,
  vala,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libical";
  version = "4.0.9";

  outputs = [
    "out"
    "dev"
  ]; # "devdoc" ];

  src = fetchFromGitHub {
    owner = "libical";
    repo = "libical";
    tag = "v${finalAttrs.version}";
    hash = "sha256-e+5PYqVG8dEaGz9S4rkqd6dcOZnavaWUk5Z6HZmRRM4=";
  };

  strictDeps = true;

  depsBuildBuild = lib.optionals (stdenv.hostPlatform != stdenv.buildPlatform) [
    # provides ical-glib-src-generator that runs during build
    libical
  ];

  nativeBuildInputs = [
    cmake
    icu
    ninja
    perl
    pkg-config
  ]
  ++ lib.optionals withIntrospection [
    gobject-introspection
    vala
    # Docs building fails:
    # https://github.com/NixOS/nixpkgs/pull/67204
    # previously with https://github.com/NixOS/nixpkgs/pull/61657#issuecomment-495579489
    # gtk-doc docbook-xsl-nons docbook_xml_dtd_43 # for docs
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    fixDarwinDylibNames
  ];
  nativeInstallCheckInputs = [
    # running libical-glib tests
    (python3.pythonOnBuildForHost.withPackages (
      pkgs: with pkgs; [
        pygobject3
      ]
    ))
  ];

  buildInputs = [
    glib
    libxml2
    icu
  ];

  cmakeFlags = [
    (lib.cmakeBool "LIBICAL_GLIB_BUILD_DOCS" false)
    (lib.cmakeBool "LIBICAL_BUILD_EXAMPLES" false)
    (lib.cmakeBool "LIBICAL_JAVA_BINDINGS" false)
    (lib.cmakeBool "LIBICAL_GOBJECT_INTROSPECTION" withIntrospection)
    (lib.cmakeBool "LIBICAL_GLIB_VAPI" withIntrospection)
    (lib.cmakeBool "LIBICAL_STATIC" stdenv.hostPlatform.isStatic)
  ]
  ++ lib.optionals (stdenv.hostPlatform != stdenv.buildPlatform) [
    (lib.cmakeFeature "IMPORT_ICAL_GLIB_SRC_GENERATOR" "${lib.getDev pkgsBuildBuild.libical}/lib/cmake/LibIcal/IcalGlibSrcGenerator.cmake")
  ];

  # Using install check so we do not have to manually set GI_TYPELIB_PATH
  # Musl does not support TZDIR.
  doInstallCheck = !stdenv.hostPlatform.isMusl;
  enableParallelChecking = false;
  preInstallCheck =
    if stdenv.hostPlatform.isDarwin then
      ''
        for testexe in $(find ./src/test -maxdepth 1 -type f -executable); do
          for lib in $(cd lib && ls *.3.dylib); do
            install_name_tool -change $lib $out/lib/$lib $testexe
          done
        done
      ''
    else
      null;
  installCheckPhase = ''
    runHook preInstallCheck

    export TZDIR=${tzdata}/share/zoneinfo
    ctest --output-on-failure

    runHook postInstallCheck
  '';

  passthru.tests = {
    pkg-config = testers.hasPkgConfigModules {
      package = finalAttrs.finalPackage;
    };
    cmake-config = testers.hasCmakeConfigModules {
      package = finalAttrs.finalPackage;
    };
  };

  __structuredAttrs = true;

  meta = {
    homepage = "https://github.com/libical/libical";
    description = "Open Source implementation of the iCalendar protocols";
    changelog = "https://github.com/libical/libical/raw/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.mpl20;
    platforms = lib.platforms.unix;
    pkgConfigModules = [
      "libical"
      "libical-glib"
    ];
    cmakeConfigModules = [
      "LibIcal"
    ];
  };
})
