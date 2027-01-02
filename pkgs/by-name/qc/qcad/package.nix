{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  installShellFiles,
  ninja,
  qt6,
}:

let
  version = "27.1.0.0";

  # QJSEngine based script bindings, required by QCAD when built with Qt 6.
  # Released together with QCAD, using the same version.
  qtjsapi = fetchFromGitHub {
    name = "qtjsapi";
    owner = "qcad";
    repo = "qtjsapi";
    tag = "v${version}";
    hash = "sha256-x+ENFttkQN0fHH5+T+gAn0lnGYw3kW3NKvqdnksHlK0=";
  };
  qcadjsapi = fetchFromGitHub {
    name = "qcadjsapi";
    owner = "qcad";
    repo = "qcadjsapi";
    tag = "v${version}";
    hash = "sha256-QU7/Hf3D9b5xvNcajQi++RYQXTJjnYIXT7kE+ibzN/M=";
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "qcad";
  inherit version;

  src = fetchFromGitHub {
    # the script bindings refer to the QCAD sources as ../qcad
    name = "qcad";
    owner = "qcad";
    repo = "qcad";
    tag = "v${finalAttrs.version}";
    hash = "sha256-wDVZxxIy+QMxBL5aB2XI/Q08eb4xaKyAFNfxqHWLFGM=";
  };

  patches = [
    # Patch directory lookup, remove __DATE__ and executable name
    ./application-dir.patch
  ];

  # Build QCAD and the script bindings, which are expected in sibling
  # directories, as one project.
  postUnpack = ''
    cp -r ${qtjsapi} qtjsapi
    cp -r ${qcadjsapi} qcadjsapi
    chmod -R u+w qtjsapi qcadjsapi
    # Don't compile the sources of qtjsapi into qcadjsapi a second time. The
    # duplicated static objects would be destroyed twice, crashing QCAD on exit.
    substituteInPlace qtjsapi/generator/CMakeInclude.txt \
      --replace-fail "target_sources(qtjsapi PUBLIC" "target_sources(qtjsapi PRIVATE"
    cat > CMakeLists.txt <<EOF
    cmake_minimum_required(VERSION 3.16)
    project(qcad-all LANGUAGES C CXX)
    add_subdirectory(qcad)
    add_subdirectory(qtjsapi)
    add_subdirectory(qcadjsapi)
    EOF
  '';

  nativeBuildInputs = [
    cmake
    installShellFiles
    ninja
    qt6.qttools
    qt6.wrapQtAppsHook
  ];

  buildInputs = [
    qt6.qt5compat
    qt6.qtbase
    qt6.qtdeclarative
    qt6.qtsvg
    qt6.qttools
  ];

  cmakeDir = "../..";

  cmakeFlags = [
    (lib.cmakeBool "BUILD_QT6" true)
    # The bundled opennurbs declares a minimum CMake version no longer supported by CMake 4
    (lib.cmakeFeature "CMAKE_POLICY_VERSION_MINIMUM" "3.10")
    (lib.cmakeBool "CMAKE_BUILD_WITH_INSTALL_RPATH" true)
    (lib.cmakeFeature "CMAKE_INSTALL_RPATH" "${placeholder "out"}/lib")
  ];

  installPhase = ''
    runHook preInstall

    cd ..
  ''
  + lib.optionalString stdenv.hostPlatform.isLinux ''
    install -Dm555 release/qcad-bin $out/bin/qcad
  ''
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    mkdir -p $out/{Applications,bin,lib}
    mv release/QCAD.app $out/Applications
    ln -s $out/Applications/QCAD.app/Contents/MacOS/QCAD $out/bin/qcad
  ''
  + ''
    install -Dm555 -t $out/lib release/libspatialindexnavel${stdenv.hostPlatform.extensions.sharedLibrary}
    install -Dm555 -t $out/lib release/libqcadcore${stdenv.hostPlatform.extensions.sharedLibrary}
    install -Dm555 -t $out/lib release/libqcadentity${stdenv.hostPlatform.extensions.sharedLibrary}
    install -Dm555 -t $out/lib release/libqcadgrid${stdenv.hostPlatform.extensions.sharedLibrary}
    install -Dm555 -t $out/lib release/libqcadsnap${stdenv.hostPlatform.extensions.sharedLibrary}
    install -Dm555 -t $out/lib release/libqcadoperations${stdenv.hostPlatform.extensions.sharedLibrary}
    install -Dm555 -t $out/lib release/libqcadstemmer${stdenv.hostPlatform.extensions.sharedLibrary}
    install -Dm555 -t $out/lib release/libqcadspatialindex${stdenv.hostPlatform.extensions.sharedLibrary}
    install -Dm555 -t $out/lib release/libqcadgui${stdenv.hostPlatform.extensions.sharedLibrary}
    install -Dm555 -t $out/lib release/libqtjsapi${stdenv.hostPlatform.extensions.sharedLibrary}
    install -Dm555 -t $out/lib release/libopennurbs${stdenv.hostPlatform.extensions.sharedLibrary}

    # QCAD looks for this name and otherwise offers to create its own desktop file
    install -Dm444 qcad.desktop $out/share/applications/org.qcad.QCAD.desktop
    install -Dm644 scripts/qcad_icon.png $out/share/icons/hicolor/256x256/apps/org.qcad.QCAD.png
    cp -r scripts $out/lib
    cp -r plugins $out/lib/plugins
    cp -r patterns $out/lib/patterns
    cp -r fonts $out/lib/fonts
    cp -r libraries $out/lib/libraries
    cp -r linetypes $out/lib/linetypes
    cp -r ts $out/lib/ts

    # QCAD replaces the Qt plugin search path by its own plugin directory
    for pluginDir in {${qt6.qtbase},${qt6.qtsvg}}/${qt6.qtbase.qtPluginPrefix}/{iconengines,imageformats,printsupport,sqldrivers,tls}; do
      if [ -d "$pluginDir" ]; then
        mkdir -p "$out/lib/plugins/$(basename "$pluginDir")"
        ln -s -t "$out/lib/plugins/$(basename "$pluginDir")" "$pluginDir"/*
      fi
    done

    install -Dm644 scripts/qcad_icon.svg $out/share/icons/hicolor/scalable/apps/org.qcad.QCAD.svg

    installManPage qcad.1

    runHook postInstall
  '';

  meta = {
    description = "2D CAD package based on Qt";
    homepage = "https://qcad.org";
    license = with lib.licenses; [
      gpl3Only
      mit # qtjsapi
    ];
    mainProgram = "qcad";
    maintainers = with lib.maintainers; [ yvesf ];
    platforms = qt6.qtbase.meta.platforms;
  };
})
