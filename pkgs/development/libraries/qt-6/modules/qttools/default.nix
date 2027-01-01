{
  pkgsBuildBuild,
  qtModule,
  makeQtToolsHook,
  stdenv,
  lib,
  qtbase,
  qtdeclarative,
  cups,
  llvmPackages,
  # clang-based c++ parser for qdoc and lupdate
  withClang ? false,
}:

qtModule rec {
  pname = "qttools";

  postPatch = ''
    substituteInPlace \
      src/qdoc/catch/CMakeLists.txt \
      src/qdoc/catch_generators/CMakeLists.txt \
      src/qdoc/catch_conversions/CMakeLists.txt \
      --replace ''\'''${CMAKE_INSTALL_INCLUDEDIR}' "$out/include"
  '';

  env.NIX_CFLAGS_COMPILE = toString [
    "-DNIX_OUTPUT_OUT=\"${placeholder "out"}\""
  ];

  buildInputs = lib.optionals withClang [
    llvmPackages.libclang
    llvmPackages.llvm
  ];

  propagatedBuildInputs = [
    qtbase
    qtdeclarative
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [ cups ];

  cmakeFlags =
    let
      # The tools imported from the build platform have to come from a build
      # configured the same way: with clang enabled, Qt6ToolsTools is expected
      # to export qdoc, which a build without clang does not provide.
      qttoolsBuildBuild = pkgsBuildBuild.qt6.qttools.override {
        inherit withClang;
      };
    in
    # Conditional is required to prevent infinite recursion during a cross build
    lib.optionals (!stdenv.buildPlatform.canExecute stdenv.hostPlatform) [
      "-DQt6LinguistTools_DIR=${qttoolsBuildBuild}/lib/cmake/Qt6LinguistTools"
      "-DQt6ToolsTools_DIR=${qttoolsBuildBuild}/lib/cmake/Qt6ToolsTools"
    ]
    ++ [
      (lib.cmakeBool "FEATURE_clang" withClang)
    ];

  postInstall = ''
    mkdir -p "$dev"
    ln -s "$out/bin" "$dev/bin"
  '';
  setupHook = makeQtToolsHook {
    inherit pname;
    cmakeFileNames = [
      "Qt6LinguistTools"
      "Qt6ToolsTools"
    ];
  };
}
