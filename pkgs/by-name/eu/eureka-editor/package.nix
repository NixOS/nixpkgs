{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchpatch2,
  cairo,
  cmake,
  fltk_1_4,
  libGL,
  libGLU,
  libjpeg,
  libpng,
  libx11,
  libxpm,
  makeWrapper,
  nix-update-script,
  versionCheckHook,
  wrapGAppsHook3,
  xdg-utils,
  zlib,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "eureka-editor";
  version = "2.1.0";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "ioan-chera";
    repo = "eureka-editor";
    tag = "eureka-${finalAttrs.version}";
    hash = "sha256-MwFa/AKFj+jV3W9YUuao4gqQbBuuyeS9dkS1IoPb0+4=";
  };

  patches = [
    (fetchpatch2 {
      name = "no-werror.patch";
      url = "https://github.com/ioan-chera/eureka-editor/commit/a0baa8541b3f11c36642634fd3031218e4c06176.patch?full_index=1";
      hash = "sha256-YkF6DHsbUBGD3PFpYuvwfR5VuC7b11o7M+BQOqzCz2Y=";
    })
  ];

  postPatch = lib.optionalString stdenv.hostPlatform.isDarwin ''
    substituteInPlace src/CMakeLists.txt \
      --replace-fail "fltk_jpeg fltk_png fltk_z" "jpeg png z"
  '';

  nativeBuildInputs = [
    cmake
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    wrapGAppsHook3
    xdg-utils
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [ makeWrapper ];

  buildInputs = [
    cairo
    fltk_1_4
    libjpeg
    libpng
    zlib
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    libGL
    libGLU
    libx11
    libxpm
  ];

  cmakeFlags = [
    (lib.cmakeFeature "BIN_DIR" "bin")
    (lib.cmakeBool "FLTK_SKIP_FLUID" true)
    (lib.cmakeBool "ENABLE_UNIT_TESTS" false)
    (lib.cmakeBool "USE_SYSTEM_FLTK" true)
    (lib.cmakeFeature "CMAKE_OSX_DEPLOYMENT_TARGET" stdenv.hostPlatform.darwinMinVersion)
  ];

  env.NIX_CFLAGS_COMPILE = "-I${lib.getDev cairo}/include/cairo";

  preInstall = lib.optionalString stdenv.hostPlatform.isLinux ''
    export XDG_DATA_HOME=$out/share HOME=$TMPDIR
  '';

  installPhase = lib.optionalString stdenv.hostPlatform.isDarwin ''
    runHook preInstall

    mkdir -p $out/Applications
    cp -r "Eureka Doom Editor.app" $out/Applications/
    makeWrapper "$out/Applications/Eureka Doom Editor.app/Contents/MacOS/Eureka Doom Editor" $out/bin/eureka

    runHook postInstall
  '';

  postInstall = ''
    install -Dm644 ../misc/eureka.6 -t $out/share/man/man6
  '';

  doInstallCheck = !stdenv.hostPlatform.isDarwin;
  nativeInstallCheckInputs = [ versionCheckHook ];

  preFixup = lib.optionalString stdenv.hostPlatform.isLinux ''
    gappsWrapperArgs+=(--add-flags "--install $out/share/eureka")
  '';

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--version-regex"
      "eureka-(.*)"
    ];
  };

  meta = {
    description = "Map editor for the classic DOOM games, and a few related games such as Heretic and Hexen";
    homepage = "https://eureka-editor.sourceforge.net";
    changelog = "https://github.com/ioan-chera/eureka-editor/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl2Plus;
    maintainers = with lib.maintainers; [ keenanweaver ];
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
    mainProgram = "eureka";
  };
})
