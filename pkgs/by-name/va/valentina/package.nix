{
  lib,
  stdenv,
  libGL,
  xercesc,
  immer,
  fetchFromGitLab,
  qbs,
  qt6,
  wrapGAppsHook3,
}:

let
  qtEnv = qt6.env "valentina-qt-env" (
    with qt6;
    [
      qtsvg
      qttools
    ]
  );
in

stdenv.mkDerivation (finalAttrs: {
  pname = "valentina";
  version = "1.1.1";

  src = fetchFromGitLab {
    owner = "smart-pattern";
    repo = "valentina";
    tag = "v${finalAttrs.version}";
    hash = "sha256-nJCZGNW0jcw1SBwKhIZB5/OgngpbvdqgepOEmGT0cwk=";
  };

  postPatch = ''
    mkdir -p qbs/modules/xerces-c
    cat > qbs/modules/xerces-c/xerces-c.qbs << EOF
    Module {
        Depends { name: "cpp" }
        cpp.includePaths: ["${xercesc}/include"]
        cpp.libraryPaths: ["${xercesc}/lib"]
        cpp.dynamicLibraries: ["xerces-c"]
    }
    EOF

    substituteInPlace qbs/modules/immersystem/immersystem.qbs \
      --replace-fail \
        'var candidates = ["/usr/include", "/usr/local/include", "/opt/homebrew/include"];' \
        'var candidates = ["${immer}/include", "/usr/include", "/usr/local/include", "/opt/homebrew/include"];'
  '';

  enableParallelBuilding = true;

  nativeBuildInputs = [
    qbs
    qt6.wrapQtAppsHook
    wrapGAppsHook3 # required for FileChooser
  ];

  buildInputs = [
    qtEnv
    qt6.qtbase
    libGL
    xercesc
    immer
  ];

  strictDeps = true;

  configurePhase = ''
    runHook preConfigure

    qbs setup-qt --settings-dir . ${qtEnv}/bin/qmake qtenv
    qbs config --settings-dir . defaultProfile qtenv
    qbs resolve --file valentina.qbs --settings-dir . config:release qbs.installPrefix:$out \
      modules.buildconfig.enableUnitTests:false modules.buildconfig.enableCcache:false \
      modules.buildconfig.enableRPath:false modules.buildconfig.treatWarningsAsErrors:false

    runHook postConfigure
  '';

  buildPhase = ''
    runHook preBuild

    qbs build --file valentina.qbs --settings-dir . config:release -j $NIX_BUILD_CORES

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    qbs install --file valentina.qbs --settings-dir . --install-root / config:release

    runHook postInstall
  '';

  dontWrapGApps = true;

  preFixup = ''
    qtWrapperArgs+=("''${gappsWrapperArgs[@]}")
    patchelf --add-rpath $out/lib/valentina $out/bin/*
  '';

  meta = {
    description = "Open source sewing pattern drafting software";
    homepage = "https://smart-pattern.com.ua/";
    changelog = "https://gitlab.com/smart-pattern/valentina/-/blob/v${finalAttrs.version}/ChangeLog.txt";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.linux;
    maintainers = [ ];
  };
})
