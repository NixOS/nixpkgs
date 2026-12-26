{
  lib,
  stdenv,
  darwinVersionInputs,
  cmake,
  ninja,
  perl,
  pkg-config,
  moveBuildTree,
  pkgsBuildBuild,
  replaceVars,
  srcs,
  patches ? [ ],
}:

args:

let
  inherit (args) pname;
  version = args.version or srcs.${pname}.version;
  src = args.src or srcs.${pname}.src;
  isCrossBuild = !stdenv.buildPlatform.canExecute stdenv.hostPlatform;
  # The CMake packages of build tools that modules install, and that builds
  # against them have to be pointed at, see ./hooks/qt-cmake-tools-hook.sh.
  # These are only the packages of runnable tools: a module's library packages,
  # such as Qt6ShaderTools or Qt6UiTools, must keep coming from the module built
  # for the host platform.
  cmakeToolsPackages = {
    qtdeclarative = [
      "Qt6QmlTools"
      "Qt6QuickTools"
    ];
    qtgrpc = [
      "Qt6GrpcTools"
      "Qt6ProtobufTools"
    ];
    qtlottie = [ "Qt6LottieTools" ];
    qtquick3d = [ "Qt6Quick3DTools" ];
    qtremoteobjects = [ "Qt6RemoteObjectsTools" ];
    qtscxml = [ "Qt6ScxmlTools" ];
    qtshadertools = [ "Qt6ShaderToolsTools" ];
    qttools = [
      "Qt6LinguistTools"
      "Qt6ToolsTools"
    ];
  };
  toolsPackages = cmakeToolsPackages.${pname} or [ ];
  # The build platform build of this very module, which is where its runnable
  # tools live.  Referencing it is only possible, and only of use, when cross
  # compiling: natively pkgsBuildBuild is this package set, so asking it for
  # this module would recurse infinitely.
  toolsPrefix = lib.optionalString (
    isCrossBuild && toolsPackages != [ ]
  ) "${pkgsBuildBuild.qt6.${pname}}";
  # The hook announces these packages to everything built against this module,
  # but it cannot do so for the module's own build, which is not a dependent of
  # itself; pass the same flags on the command line there.
  toolsFlags = lib.pipe toolsPackages [
    # Leave out what the module points at itself, the way qttools does for
    # tools that depend on how the build platform build was configured.
    (lib.filter (
      package: !lib.any (flag: lib.hasPrefix "-D${package}_DIR" flag) (args.cmakeFlags or [ ])
    ))
    (map (package: "-D${package}_DIR=${toolsPrefix}/lib/cmake/${package}"))
    # There is nowhere else to point a native build, which finds these anyway
    (lib.optionals (toolsPrefix != ""))
  ];
in
stdenv.mkDerivation (
  args
  // {
    inherit pname version src;
    patches = args.patches or patches.${pname} or [ ];

    buildInputs =
      args.buildInputs or [ ] ++ lib.optionals stdenv.hostPlatform.isDarwin darwinVersionInputs;
    nativeBuildInputs =
      (args.nativeBuildInputs or [ ])
      ++ [
        cmake
        ninja
        perl
        pkg-config
      ]
      ++ lib.optionals stdenv.hostPlatform.isDarwin [ moveBuildTree ];
    propagatedBuildInputs =
      (lib.warnIf (args ? qtInputs) "qt6.qtModule's qtInputs argument is deprecated" args.qtInputs or [ ])
      ++ (args.propagatedBuildInputs or [ ]);

    strictDeps = true;

    cmakeFlags = [
      # be more verbose
      "--log-level=STATUS"
      # don't leak OS version into the final output
      # https://bugreports.qt.io/browse/QTBUG-136060
      "-DCMAKE_SYSTEM_VERSION="
    ]
    ++ lib.optionals stdenv.hostPlatform.isDarwin [
      "-DQT_NO_XCODE_MIN_VERSION_CHECK=ON"
      # This is only used for the min version check, which we disabled above.
      # When this variable is not set, cmake tries to execute xcodebuild
      # to query the version.
      "-DQT_INTERNAL_XCODE_VERSION=0.1"
    ]
    ++ toolsFlags
    ++ args.cmakeFlags or [ ];

    moveToDev = false;

    outputs =
      args.outputs or [
        "out"
        "dev"
      ];
    separateDebugInfo = args.separateDebugInfo or true;

    dontWrapQtApps = args.dontWrapQtApps or true;

    __structuredAttrs = true;

    # Tell everything built against this module where to find the CMake packages
    # of its build tools, see the hook for details.  @out@ is left to the
    # substituteAll that fixupPhase runs on this file, as only the module's own
    # build knows where it is installed.
    setupHook = replaceVars ./hooks/qt-cmake-tools-hook.sh {
      qtToolsPrefix = toolsPrefix;
      qtToolsPackages = toString toolsPackages;
      out = null;
    };
  }
)
// {
  meta =

    let
      pos = builtins.unsafeGetAttrPos "pname" args;
    in
    {
      homepage = "https://www.qt.io/";
      description = "Cross-platform application framework for C++";
      license = with lib.licenses; [
        fdl13Plus
        gpl2Plus
        lgpl21Plus
        lgpl3Plus
      ];
      maintainers = with lib.maintainers; [
        nickcao
      ];
      platforms = lib.platforms.unix;
      position = "${pos.file}:${toString pos.line}";
    }
    // (args.meta or { });
}
