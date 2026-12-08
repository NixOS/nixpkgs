{
  lib,
  buildDotnetModule,
  cctools,
  darwin,
  dotnetCorePackages,
  fetchFromForgejo,
  libx11,
  libgdiplus,
  moltenvk,
  ffmpeg,
  openal,
  libsoundio,
  sndio,
  stdenv,
  pulseaudio,
  vulkan-loader,
  glew,
  libGL,
  libice,
  libsm,
  libxcursor,
  libxext,
  libxi,
  libxrandr,
  udev,
  SDL2,
  sdl3,
  gtk3,
  wrapGAppsHook3,
}:

buildDotnetModule rec {
  pname = "ryubing";
  version = "1.4.0";

  src = fetchFromForgejo {
    domain = "git.ryujinx.app";
    owner = "projects";
    repo = "Ryubing";
    tag = version;
    hash = "sha256-TWnB0IqqPEtSmWMxqAv3MAN0EHKWl/vTR10P9/EZmzc=";
  };

  nativeBuildInputs =
    lib.optional stdenv.hostPlatform.isLinux wrapGAppsHook3
    ++ lib.optionals stdenv.hostPlatform.isDarwin [
      cctools
      darwin.sigtool
    ];

  # The NoDependencies build of SkiaSharp has no fontconfig, so Avalonia finds no
  # fonts and crashes at startup. Use the regular one, which nixpkgs links to fontconfig.
  postPatch = ''
    substituteInPlace Directory.Packages.props src/Ryujinx/Ryujinx.csproj src/Ryujinx.HLE/Ryujinx.HLE.csproj \
      --replace-fail "SkiaSharp.NativeAssets.Linux.NoDependencies" "SkiaSharp.NativeAssets.Linux"
  '';

  enableParallelBuilding = false;

  dotnet-sdk = dotnetCorePackages.sdk_10_0;
  dotnet-runtime = dotnetCorePackages.runtime_10_0;

  nugetDeps = ./deps.json;

  runtimeDeps = [
    libx11
    libgdiplus
    sdl3
    openal
    libsoundio
    sndio
    vulkan-loader
    ffmpeg

    # Avalonia UI
    glew
    libice
    libsm
    libxcursor
    libxext
    libxi
    libxrandr
    gtk3

    # Headless executable
    libGL

    # Warning dialog when run as root
    SDL2
  ]
  ++ lib.optionals (!stdenv.hostPlatform.isDarwin) [
    udev
    pulseaudio
  ]
  ++ lib.optional stdenv.hostPlatform.isDarwin moltenvk;

  projectFile = "Ryujinx.sln";
  testProjectFile = "src/Ryujinx.Tests/Ryujinx.Tests.csproj";

  # Tests on Darwin currently fail because of Ryujinx.Tests.Unicorn
  doCheck = !stdenv.hostPlatform.isDarwin;
  # The test host crashes in Ryujinx.Tests.Cpu on aarch64; upstream only runs the tests on x86_64
  testFilters = lib.optionals stdenv.hostPlatform.isAarch64 [
    "FullyQualifiedName!~Ryujinx.Tests.Cpu."
  ];

  dotnetFlags = [
    "/p:ExtraDefineConstants=DISABLE_UPDATER%2CFORCE_EXTERNAL_BASE_DIR"
  ];

  executables = [
    "Ryujinx"
  ];

  makeWrapperArgs = lib.optionals stdenv.hostPlatform.isLinux [
    # Without this Ryujinx fails to start on wayland. See https://github.com/Ryujinx/Ryujinx/issues/2714
    "--set"
    "SDL_VIDEODRIVER"
    "x11"
  ];

  preInstall = lib.optionalString stdenv.hostPlatform.isLinux ''
    # workaround for https://github.com/Ryujinx/Ryujinx/issues/2349
    mkdir -p $out/lib/sndio-6
    ln -s ${sndio}/lib/libsndio.so $out/lib/sndio-6/libsndio.so.6
  '';

  preFixup = ''
    ${lib.optionalString stdenv.hostPlatform.isLinux ''
      pushd ${src}/distribution/linux

      install -D ./app.ryujinx.Ryujinx.desktop $out/share/applications/app.ryujinx.Ryujinx.desktop
      install -D ./Ryujinx.sh $out/bin/Ryujinx.sh
      install -D ./mime/Ryujinx.xml $out/share/mime/packages/Ryujinx.xml
      install -D ./appimage/app.ryujinx.Ryujinx.appdata.xml $out/share/metainfo/app.ryujinx.Ryujinx.appdata.xml
      install -D ../misc/Logo.png $out/share/icons/hicolor/256x256/apps/app.ryujinx.Ryujinx.png

      popd
    ''}

    # Don't make a softlink on OSX because of its case insensitivity
    ${lib.optionalString (!stdenv.hostPlatform.isDarwin) "ln -s $out/bin/Ryujinx $out/bin/ryujinx"}
  '';

  passthru.updateScript = ./updater.sh;

  meta = {
    homepage = "https://ryujinx.app";
    # historical changelog https://git.ryujinx.app/projects/Ryubing/wiki/Changelog
    changelog = "https://git.ryujinx.app/projects/Ryubing/releases/tag/${src.tag}";
    description = "Experimental Nintendo Switch Emulator written in C# (community fork of Ryujinx)";
    longDescription = ''
      Ryujinx is an open-source Nintendo Switch emulator, created by gdkchan,
      written in C#. This emulator aims at providing excellent accuracy and
      performance, a user-friendly interface and consistent builds. It was
      written from scratch and development on the project began in September
      2017. The project has since been abandoned on October 1st 2024 and QoL
      updates are now managed under a fork.
    '';
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      jk
      artemist
      willow
    ];
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
      "aarch64-darwin"
    ];
    mainProgram = "Ryujinx";
  };
}
