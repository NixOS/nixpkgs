{
  lib,
  stdenv,
  buildDotnetModule,
  dotnetCorePackages,
  fetchFromGitHub,
  fetchpatch2,
  fetchurl,
  pkg-config,
  nasm,
  openal,
  nativefiledialog-extended,
  xdg-utils,
  makeDesktopItem,
  copyDesktopItems,
  libGL,
  libxkbcommon,
  wayland,
  libx11,
  libxcursor,
  libxrandr,
  libxi,
  libxinerama,
  fontconfig,
}:

let
  # Minimal, decode-only, network-disabled FFmpeg 5.1 shared libraries for bundled local cutscenes.
  # Upstream's video backend (Walgelijk.OpenTK.MotionTK) binds against FFmpeg.AutoGen 5.x (.so.59 ABI)
  # and throws System.NotSupportedException with ffmpeg_6. Can be dropped once upstream upgrades to FFmpeg 6+.
  ffmpeg_5 = stdenv.mkDerivation rec {
    pname = "ffmpeg";
    version = "5.1.10";

    src = fetchurl {
      url = "https://ffmpeg.org/releases/ffmpeg-${version}.tar.xz";
      hash = "sha256-OSMG1vxF2rDp4OpVOB4HGELoOi+zHTIK7aQEd6d2YpM=";
    };

    nativeBuildInputs = [
      nasm
      pkg-config
    ];
    enableParallelBuilding = true;

    configureFlags = [
      "--enable-shared"
      "--disable-static"
      "--disable-programs"
      "--disable-doc"
      "--disable-encoders"
      "--disable-muxers"
      "--disable-devices"
      "--disable-filters"
      "--disable-network"
      "--enable-gpl"
      "--enable-version3"
    ];
  };
in
buildDotnetModule rec {
  pname = "madness-interactive-reloaded";
  version = "0.51.1-beta";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "studio-minus";
    repo = "madness-interactive-reloaded";
    rev = "v${version}";
    fetchSubmodules = true; # Automatically pulls src/BigGustave
    hash = "sha256-4LRCwnZJPxojoDCdBZ2dJmmMAiBubu98SvM+amY4wNo=";
  };

  patches = [
    # Fix Lib.Harmony package resolution during .NET build (upstream PR #426)
    (fetchpatch2 {
      name = "fix-harmony-build.patch";
      url = "https://github.com/studio-minus/madness-interactive-reloaded/commit/aaaba84f8fdb9bcd21e240827eea44c0ba14cf7c.patch?full_index=1";
      includes = [
        "src/MIR.sln"
        "src/MadnessInteractiveReloaded/MIR.csproj"
      ];
      hash = "sha256-ucOULJClGrCXOFRqRTh83PRU2rhSvW1ZSVs+UG7keKA=";
    })
  ];

  # Upstream PR #426 adds SkiaSharp.NativeAssets.Linux 3.116.1 while Walgelijk 0.30.0 uses
  # SkiaSharp 2.88.9, causing SkiaSharp.SKData to fail initialization (ABI 116 vs 88).
  # Pin the Linux native assets to 2.88.9 to match the managed assembly.
  postPatch = ''
    substituteInPlace src/MadnessInteractiveReloaded/MIR.csproj \
      --replace-fail \
        'Include="SkiaSharp.NativeAssets.Linux" Version="3.116.1"' \
        'Include="SkiaSharp.NativeAssets.Linux" Version="2.88.9"'
  '';

  projectFile = "src/MadnessInteractiveReloaded/MIR.csproj";
  executables = [ "MIR" ];
  nugetDeps = ./deps.json;

  dotnet-sdk = dotnetCorePackages.combinePackages [
    dotnetCorePackages.sdk_9_0
    dotnetCorePackages.sdk_8_0
  ];
  dotnet-runtime = dotnetCorePackages.runtime_9_0;

  env.DOTNET_ROOT = "${dotnet-sdk}/share/dotnet";

  dotnetFlags = [
    "-p:PublishTrimmed=true"
    "-p:TrimMode=partial"
    "-p:DebugType=none"
  ];

  nativeBuildInputs = [ copyDesktopItems ];

  # Automatically injected into LD_LIBRARY_PATH by buildDotnetModule
  runtimeDeps = [
    ffmpeg_5
    openal
    nativefiledialog-extended
    libGL
    libxkbcommon
    wayland
    libx11
    libxcursor
    libxrandr
    libxi
    libxinerama
    fontconfig
  ];

  # Game resolves its resources/ directory relative to the current working directory
  makeWrapperArgs = [
    "--chdir"
    "${placeholder "out"}/lib/${pname}"
    "--prefix"
    "PATH"
    ":"
    "${lib.makeBinPath [ xdg-utils ]}"
  ];

  # Drop stray Windows FFmpeg DLLs if copied by the csproj, symlink our minimal FFmpeg 5.1 libs,
  # and install the icon for the desktop entry
  postInstall = ''
    rm -f $out/lib/${pname}/*.dll.win* $out/lib/${pname}/avcodec-*.dll $out/lib/${pname}/avformat-*.dll
    ln -sf ${ffmpeg_5}/lib/lib*.so.* $out/lib/${pname}/
    install -Dm644 $out/lib/${pname}/resources/textures/icon.png $out/share/pixmaps/${pname}.png
  '';

  desktopItems = [
    (makeDesktopItem {
      name = pname;
      exec = "MIR";
      icon = pname;
      desktopName = "Madness Interactive Reloaded";
      comment = "Moddable action video game based on Madness Combat";
      categories = [
        "Game"
        "ActionGame"
      ];
    })
  ];

  meta = {
    description = "Moddable action video game based on Madness Combat";
    homepage = "https://studiominus.nl/madness-interactive-reloaded";
    license = with lib.licenses; [
      gpl3Only
      mit
      asl20
    ];
    maintainers = with lib.maintainers; [ richardscharf ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "MIR";
  };
}
