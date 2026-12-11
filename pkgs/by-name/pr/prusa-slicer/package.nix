{
  clangStdenv,
  lib,
  binutils,
  fetchFromGitHub,
  cmake,
  pkg-config,
  wrapGAppsHook3,
  boost186,
  cereal,
  cgal_5,
  curl,
  dbus,
  eigen,
  expat,
  glew,
  glib,
  glib-networking,
  gmp,
  gtk3,
  hicolor-icon-theme,
  hidapi,
  libpng,
  mpfr,
  nanosvg,
  nlopt,
  nlohmann_json,
  opencascade-occt_7_6_1,
  openvdb,
  qhull,
  onetbb,
  wxwidgets_3_2,
  libx11,
  libbgcode,
  heatshrink,
  catch2_3,
  webkitgtk_4_1,
  ctestCheckHook,
  withSystemd ? lib.meta.availableOn clangStdenv.hostPlatform systemdLibs,
  systemdLibs,
  udevCheckHook,
  z3,
  libjpeg,
  nix-update-script,
  wxGTK-override ? null,
  opencascade-override ? null,
}:
let
  nanosvg-fltk = nanosvg.overrideAttrs (old: {
    pname = "nanosvg-fltk";
    version = "unstable-2022-12-22";

    src = fetchFromGitHub {
      owner = "fltk";
      repo = "nanosvg";
      rev = "abcd277ea45e9098bed752cf9c6875b533c0892f";
      hash = "sha256-WNdAYu66ggpSYJ8Kt57yEA4mSTv+Rvzj9Rm1q765HpY=";
    };
  });
  wxGTK-override' = if wxGTK-override == null then wxwidgets_3_2 else wxGTK-override;
  opencascade-override' =
    if opencascade-override == null then opencascade-occt_7_6_1 else opencascade-override;
in
clangStdenv.mkDerivation (finalAttrs: {
  pname = "prusa-slicer";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "2.9.7";
=======
<<<<<<< HEAD
  version = "2.9.7";
=======
  version = "2.9.8";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "2.9.8";
=======
  version = "2.9.7";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  # Build with clang even on Linux, because GCC uses absolutely obscene amounts of memory
  # on this particular code base (OOM with 32GB memory and --cores 16 on GCC, succeeds
  # with --cores 32 on clang).
  src = fetchFromGitHub {
    owner = "prusa3d";
    repo = "PrusaSlicer";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-0NR3ob43ZFGBb8xGTNCX+X6sqeWSqcWrMYSD97K5Ps4=";
=======
<<<<<<< HEAD
    hash = "sha256-0NR3ob43ZFGBb8xGTNCX+X6sqeWSqcWrMYSD97K5Ps4=";
=======
    hash = "sha256-L0Kt8x9Z4E3Hex46quRTcAZiGnPsbcc1DY7LXa5ANzQ=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-L0Kt8x9Z4E3Hex46quRTcAZiGnPsbcc1DY7LXa5ANzQ=";
=======
    hash = "sha256-0NR3ob43ZFGBb8xGTNCX+X6sqeWSqcWrMYSD97K5Ps4=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    rev = "version_${finalAttrs.version}";
  };

  # only applies to prusa slicer because super-slicer overrides *all* patches
  patches = [
    # https://github.com/NixOS/nixpkgs/issues/415703
    # https://gitlab.archlinux.org/archlinux/packaging/packages/prusa-slicer/-/merge_requests/5
    ./allow_wayland.patch
    # Pick https://github.com/prusa3d/PrusaSlicer/pull/14207 to remove unused and insecure ilmbase dependency
    ./no-ilmbase.patch
    # catch2 3.15 support
    # https://github.com/prusa3d/PrusaSlicer/pull/15462
    ./catch2_3_15.patch
  ];

  # (not applicable to super-slicer fork)
  postPatch = lib.optionalString (finalAttrs.pname == "prusa-slicer") (
    # Patch required for GCC 14, but breaks on clang
    lib.optionalString clangStdenv.cc.isGNU ''
      substituteInPlace src/slic3r-arrange/include/arrange/DataStoreTraits.hpp \
        --replace-fail \
        "WritableDataStoreTraits<ArrItem>::template set" \
        "WritableDataStoreTraits<ArrItem>::set"
    ''
    # Make Gcode viewer open newer bgcode files.
    + ''
      substituteInPlace src/platform/unix/PrusaGcodeviewer.desktop \
        --replace-fail 'MimeType=text/x.gcode;' 'MimeType=application/x-bgcode;text/x.gcode;'
    ''
    # Make PrusaSlicer handle the url "prusaslicer://"
    + ''
      substituteInPlace src/platform/unix/PrusaSlicer.desktop \
        --replace-fail \
        'Exec=prusa-slicer %F' \
        'Exec=prusa-slicer %U'

      substituteInPlace src/platform/unix/PrusaSlicer.desktop \
        --replace-fail \
        'MimeType=model/stl;application/vnd.ms-3mfdocument;application/prs.wavefront-obj;application/x-amf;' \
        'MimeType=model/stl;application/vnd.ms-3mfdocument;application/prs.wavefront-obj;application/x-amf;x-scheme-handler/prusaslicer;'
    ''
    # src/slic3r/GUI/GUI_App.hpp:337:67: error: only virtual member functions can be marked 'override'
    + lib.optionalString clangStdenv.hostPlatform.isDarwin ''
      substituteInPlace src/slic3r/GUI/GUI_App.hpp \
        --replace-fail \
        'void            OSXStoreOpenFiles(const wxArrayString &files) override;' \
        'void            OSXStoreOpenFiles(const wxArrayString &files);'
    ''
  );

  nativeBuildInputs = [
    cmake
    pkg-config
    wxGTK-override'
  ]
  ++ lib.optionals clangStdenv.hostPlatform.isLinux [
    wrapGAppsHook3
    udevCheckHook
  ];

  buildInputs = [
    boost186 # does not build with 1.87, see https://github.com/prusa3d/PrusaSlicer/issues/13799
    cereal
    cgal_5
    curl
    eigen
    expat
    glew
    gmp
    hidapi
    libpng
    mpfr
    nanosvg-fltk
    nlopt
    opencascade-override'
    openvdb
    qhull
    onetbb
    wxGTK-override'
    libbgcode
    heatshrink
    catch2_3
    z3
    nlohmann_json
  ]
  ++ lib.optionals clangStdenv.hostPlatform.isLinux [
    binutils
    dbus
    glib
    glib-networking
    gtk3
    hicolor-icon-theme
    libx11
    webkitgtk_4_1
  ]
  ++ lib.optionals withSystemd [
    systemdLibs
  ]
  ++ lib.optionals clangStdenv.hostPlatform.isDarwin [
    libjpeg
  ];

  strictDeps = true;

  separateDebugInfo = true;

  doInstallCheck = clangStdenv.hostPlatform.isLinux;

  env = {
    # The build system uses custom logic - defined in
    # cmake/modules/FindNLopt.cmake in the package source - for finding the nlopt
    # library, which doesn't pick up the package in the nix store.  We
    # additionally need to set the path via the NLOPT environment variable.
    NLOPT = nlopt;
  }
  // lib.optionalAttrs withSystemd {
    # prusa-slicer uses dlopen on `libudev.so` at runtime
    NIX_LDFLAGS = "-ludev";
  }
  // lib.optionalAttrs clangStdenv.hostPlatform.isDarwin {
    NIX_LDFLAGS = "-framework WebKit";
  };

  prePatch = ''
    # Since version 2.5.0 of nlopt we need to link to libnlopt, as libnlopt_cxx
    # now seems to be integrated into the main lib.
    sed -i 's|nlopt_cxx|nlopt|g' cmake/modules/FindNLopt.cmake

    # Disable slic3r_jobs_tests.cpp as the test fails sometimes
    sed -i 's|slic3r_jobs_tests.cpp||g' tests/slic3rutils/CMakeLists.txt

    # prusa-slicer expects the OCCTWrapper shared library in the same folder as
    # the executable when loading STEP files. We force the loader to find it in
    # the usual locations (i.e. LD_LIBRARY_PATH) instead. See the manpage
    # dlopen(3) for context.
    if [ -f "src/libslic3r/Format/STEP.cpp" ]; then
      substituteInPlace src/libslic3r/Format/STEP.cpp \
        --replace-fail 'libpath /= "OCCTWrapper.so";' 'libpath = "OCCTWrapper.so";'
    fi
    # https://github.com/prusa3d/PrusaSlicer/issues/9581
    if [ -f "cmake/modules/FindEXPAT.cmake" ]; then
      rm cmake/modules/FindEXPAT.cmake
    fi

    # Fix resources folder location on macOS
    substituteInPlace src/${
      if finalAttrs.pname == "prusa-slicer" then "CLI/Setup.cpp" else "PrusaSlicer.cpp"
    } \
      --replace-fail "#ifdef __APPLE__" "#if 0"
  '';

  cmakeFlags = [
    (lib.cmakeFeature "SLIC3R_STATIC" "0")
    (lib.cmakeFeature "SLIC3R_FHS" "1")
    (lib.cmakeFeature "SLIC3R_GTK" "3")
    (lib.cmakeFeature "CMAKE_CXX_FLAGS" "-DBOOST_LOG_DYN_LINK")
    # there is many different min versions set across different
    # Find*.cmake files, substituting them all is not viable
    (lib.cmakeFeature "CMAKE_POLICY_VERSION_MINIMUM" "3.10")
  ];

  postInstall =
    lib.optionalString clangStdenv.hostPlatform.isLinux ''
      ln -s "$out/bin/prusa-slicer" "$out/bin/prusa-gcodeviewer"

      mkdir -p "$out/lib"
      mv -v $out/bin/*.* $out/lib/

      mkdir -p "$out"/share/mime/packages
      cat << EOF > "$out"/share/mime/packages/prusa-gcode-viewer.xml
      <?xml version="1.0" encoding="UTF-8"?>
      <mime-info xmlns="http://www.freedesktop.org/standards/shared-mime-info">
        <mime-type type="application/x-bgcode">
          <comment xml:lang="en">Binary G-code file</comment>
          <glob pattern="*.bgcode"/>
        </mime-type>
      </mime-info>
      EOF
    ''
    + lib.optionalString clangStdenv.hostPlatform.isDarwin ''
      # remove unused files
      rm $out/bin/*.a

      # generate app bundle
      local bundleContents=$out/Applications/PrusaSlicer.app/Contents
      install -Dm444 src/Info.plist -t $bundleContents
      mkdir $bundleContents/{MacOS,Resources}
      ln -s $out/bin/PrusaSlicer $bundleContents/MacOS/PrusaSlicer
      for icon in $out/share/PrusaSlicer/icons/*.icns; do
        ln -s $icon $bundleContents/Resources/
      done
    '';

  preFixup = lib.optionalString clangStdenv.hostPlatform.isLinux ''
    gappsWrapperArgs+=(
      --prefix LD_LIBRARY_PATH : "$out/lib"
    )
  '';

  doCheck = true;
  nativeCheckInputs = [ ctestCheckHook ];
  checkFlags = [
    "--force-new-ctest-process"
    "-E"
    "libslic3r_tests|sla_print_tests"
  ];

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--version-regex"
      "^version_(.+)$"
    ];
  };

  meta = {
    description = "G-code generator for 3D printer";
    homepage = "https://github.com/prusa3d/PrusaSlicer";
    changelog = "https://github.com/prusa3d/PrusaSlicer/releases/tag/version_${finalAttrs.version}";
    license = lib.licenses.agpl3Plus;
    maintainers = with lib.maintainers; [
      tweber
      AAAAAASomeThingsFailToEvaluate
      fliegendewurst
    ];
    mainDarwinApp = "PrusaSlicer.app";
    platforms = lib.platforms.unix;
  };
})
