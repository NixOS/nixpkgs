{
  lib,
  stdenv,
  fetchFromGitLab,
  fetchpatch,
  nix-update-script,

  SDL2,
  boost,
  bullet,
  cmake,
  collada-dom,
  ffmpeg,
  libxt,
  lua5_2_compat,
  luajit,
  lz4,
  makeWrapper,
  mygui,
  openal,
  openscenegraph,
  pkg-config,
  qt6Packages,
  recastnavigation,
  unshield,
  yaml-cpp,

  GLPreference ? "GLVND",
}:
let
  lua = lua5_2_compat;
  inherit (stdenv.hostPlatform) isDarwin isLinux isAarch64;
  isAarch64Linux = isLinux && isAarch64;
in
assert lib.assertOneOf "GLPreference" GLPreference [
  "GLVND"
  "LEGACY"
];
stdenv.mkDerivation (finalAttrs: {
  pname = "openmw";
  version = "0.51.0";

  __structuredAttrs = true;
  strictDeps = true;

  osg' = (openscenegraph.override { colladaSupport = true; }).overrideAttrs (oldAttrs: {
    patches = (oldAttrs.patches or [ ]) ++ [
      (fetchpatch {
        # Darwin: Without this patch, OSG won't build osgdb_png.so, which is required by OpenMW.
        name = "darwin-osg-plugins-fix.patch";
        url = "https://gitlab.com/OpenMW/openmw-dep/-/raw/1305497c009dc0e7a6a70fe14f0a2f92b96cbcb4/macos/osg.patch";
        hash = "sha256-G8Y+fnR6FRGxECWrei/Ixch3A3PkRfH6b5q9iawsSCY=";
      })
    ];
    cmakeFlags =
      (oldAttrs.cmakeFlags or [ ])
      ++ [
        "-Wno-dev"
        (lib.cmakeFeature "OpenGL_GL_PREFERENCE" GLPreference)
        (lib.cmakeBool "BUILD_OSG_PLUGINS_BY_DEFAULT" false)
        (lib.cmakeBool "BUILD_OSG_DEPRECATED_SERIALIZERS" false)
      ]
      ++ (map (plugin: lib.cmakeBool "BUILD_OSG_PLUGIN_${plugin}" true) [
        "BMP"
        "DAE"
        "DDS"
        "FREETYPE"
        "JPEG"
        "OSG"
        "PNG"
        "TGA"
      ]);
  });

  bullet' = bullet.overrideAttrs (oldAttrs: {
    cmakeFlags = (oldAttrs.cmakeFlags or [ ]) ++ [
      "-Wno-dev"
      (lib.cmakeFeature "OpenGL_GL_PREFERENCE" GLPreference)
      (lib.cmakeBool "USE_DOUBLE_PRECISION" true)
      (lib.cmakeBool "BULLET2_MULTITHREADING" true)
    ];
  });

  src = fetchFromGitLab {
    owner = "OpenMW";
    repo = "openmw";
    tag = "openmw-${finalAttrs.version}";
    hash = "sha256-D+2nEQRkAjmDvRoas9bYPmdygQYT3MAv46n73OonE0o=";
  };

  postPatch = ''
    sed '1i#include <memory>' -i components/myguiplatform/myguidatamanager.cpp # gcc12

    # components/misc/scalableicon.cpp uses QtSvg
    substituteInPlace components/CMakeLists.txt \
      --replace-fail 'target_link_libraries(components_qt components Qt::Widgets Qt::Core)' \
        'target_link_libraries(components_qt components Qt::Widgets Qt::Core Qt::Svg)'
  ''
  # Don't fix Darwin app bundle
  + lib.optionalString isDarwin ''
    sed -i '/fixup_bundle/d' CMakeLists.txt

    # Qt only finds plugin CMake packages in qtbase's prefix
    substituteInPlace CMakeLists.txt \
      --replace-fail 'get_property(QT_QSVG_PLUGIN_PATH' \
        'find_package(Qt6QSvgPlugin REQUIRED PATHS ${qt6Packages.qtsvg}/lib/cmake/Qt6Gui NO_DEFAULT_PATH)
        find_package(Qt6QSvgIconPlugin REQUIRED PATHS ${qt6Packages.qtsvg}/lib/cmake/Qt6Gui NO_DEFAULT_PATH)
        get_property(QT_QSVG_PLUGIN_PATH'
  '';

  nativeBuildInputs = [
    cmake
    pkg-config
  ]
  ++ (with qt6Packages; [
    wrapQtAppsHook
  ])
  ++ lib.optionals isDarwin [ makeWrapper ];

  # If not set, OSG plugin .so files become shell scripts on Darwin.
  dontWrapQtApps = isDarwin;

  buildInputs = [
    SDL2
    boost
    collada-dom
    ffmpeg
    libxt
    (if isAarch64Linux then lua else luajit)
    lz4
    mygui
    openal
    recastnavigation
    unshield
    yaml-cpp
  ]
  ++ (with qt6Packages; [
    qttools
  ])
  ++ lib.optionals isDarwin [ qt6Packages.qtsvg ]
  ++ (with finalAttrs; [
    bullet'
    osg'
  ]);

  cmakeFlags = [
    (lib.cmakeFeature "OpenGL_GL_PREFERENCE" GLPreference)
    (lib.cmakeBool "USE_LUAJIT" (!isAarch64Linux))
    (lib.cmakeBool "OPENMW_USE_SYSTEM_RECASTNAVIGATION" true)
    (lib.cmakeBool "OPENMW_OSX_DEPLOYMENT" isDarwin)
  ];

  postInstall = lib.optionalString isDarwin ''
    mkdir -p $out/Applications $out/bin
    mv $out/OpenMW.app $out/OpenMW-CS.app $out/Applications/
    for exe in $out/Applications/OpenMW.app/Contents/MacOS/*; do
      makeWrapper "$exe" "$out/bin/$(basename "$exe")"
    done
    makeWrapper $out/Applications/OpenMW-CS.app/Contents/MacOS/OpenMW-CS $out/bin/openmw-cs
  '';

  env.LANG = "C.UTF-8";

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--version-regex"
      "openmw-(.*)"
    ];
  };

  meta = {
    description = "Unofficial open source engine reimplementation of the game Morrowind";
    changelog = "https://gitlab.com/OpenMW/openmw/-/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    homepage = "https://openmw.org";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [
      marius851000
      sigmasquadron
      iedame
    ];
    platforms = with lib.platforms; linux ++ darwin ++ windows;
    # Nixpkgs' NT infrastructure is currently incapable of building this.
    badPlatforms = lib.platforms.windows;
  };
})
