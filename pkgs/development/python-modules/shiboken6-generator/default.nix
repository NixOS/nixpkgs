{
  lib,
  fetchgit,
  llvmPackages,
  python,
  cmake,
  stdenv,
  makeShellWrapper,
}:

let
  stdenv' = if stdenv.cc.isClang then stdenv else llvmPackages.stdenv;
in
stdenv'.mkDerivation (finalAttrs: {
  pname = "shiboken6-generator";
  version = "6.12.0";

  src = fetchgit {
    url = "https://code.qt.io/pyside/pyside-setup.git";
    tag = "v${finalAttrs.version}";
    hash = "sha256-RZUcY1Os6xlFWQ54XJw0BMUGOw8Pe9uevHAqA34PZZQ=";
  };

  patches = [
    ./fix-include-qt-headers.patch
  ];

  sourceRoot = "${finalAttrs.src.name}/sources/shiboken6_generator";

  nativeBuildInputs = [
    cmake
    python.pkgs.ninja
    (python.withPackages (ps: [
      ps.packaging
      ps.setuptools
    ]))
    makeShellWrapper
  ];

  buildInputs = [
    llvmPackages.llvm
    llvmPackages.libclang
    python.pkgs.qt6.qtbase
  ];

  cmakeFlags = [
    "-Dis_pyside6_superproject_build=1"
  ];

  strictDeps = true;

  dontWrapQtApps = true;

  postInstall = ''
    cd ../../..
    chmod +w .
    # setup.py looks for qtpaths6 on PATH, where strictDeps does not put qtbase
    python3 setup.py egg_info --build-type=shiboken6-generator \
      --qtpaths=${lib.getExe' python.pkgs.qt6.qtbase "qtpaths6"}
    cp -r shiboken6_generator.egg-info $out/${python.sitePackages}/
  '';

  postFixup = ''
    wrapProgramShell $out/bin/shiboken6 --add-flags '--typesystem-paths=$NIXPKGS_SHIBOKEN6_TYPESYSTEMS_PATH'
  '';

  setupHook = ./shiboken6-hook.sh;

  meta = {
    description = "Generator for the pyside6 Qt bindings - tools";
    license = with lib.licenses; [
      lgpl3Only
      gpl2Only
      gpl3Only
    ];
    homepage = "https://wiki.qt.io/Qt_for_Python";
    changelog = "https://code.qt.io/cgit/pyside/pyside-setup.git/tree/doc/changelogs/changes-${finalAttrs.version}?h=v${finalAttrs.version}";
    maintainers = [ ];
    platforms = lib.platforms.all;
    mainProgram = "shiboken6";
  };
})
