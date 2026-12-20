{
  lib,
  buildDotnetModule,
  dotnetCorePackages,
  fetchFromGitHub,
  nix-update-script,

  ffmpeg,
  fontconfig,
  gtk3,
  libGL,
  libice,
  libsm,
  libx11,
  libxcursor,
  libxext,
  libxi,
  libxrandr,
  mpv-unwrapped,
  tesseract,
}:

let
  # Subtitle Edit passes its own --tessdata-dir (it downloads the language
  # models into ~/.config/Subtitle Edit), so only the tesseract binary is used.
  tesseract' = tesseract.override { enableLanguages = [ ]; };
in
buildDotnetModule (finalAttrs: {
  pname = "subtitleedit";
  version = "5.4.0";

  src = fetchFromGitHub {
    owner = "SubtitleEdit";
    repo = "subtitleedit";
    tag = "v${finalAttrs.version}";
    hash = "sha256-jaufgTAWcjR3D0y1Z+47iJkYtdfibuWzngLKkRe1z/4=";
  };

  projectFile = "src/ui/UI.csproj";
  nugetDeps = ./deps.json;

  dotnet-sdk = dotnetCorePackages.sdk_10_0;
  dotnet-runtime = dotnetCorePackages.runtime_10_0;

  executables = [ "SubtitleEdit" ];

  __structuredAttrs = true;
  strictDeps = true;

  # libmpv and the FFmpeg libraries are only searched for in hard-coded
  # absolute paths. Nix doesn't see these (UTF-16) store paths as references,
  # so mpv is also kept in runtimeDeps.
  postPatch = ''
    substituteInPlace src/ui/Logic/VideoPlayers/LibMpvDynamic/LibMpvDynamicPlayer.cs \
      --replace-fail '"/app/lib",' '"${lib.getLib mpv-unwrapped}/lib",'
    substituteInPlace src/ui/Logic/VideoPlayers/Ffmpeg/FfmpegLibraries.cs \
      --replace-fail '"/app/lib";' '"${lib.getLib ffmpeg}/lib";'
  '';

  # dlopen'd at runtime: Avalonia/SkiaSharp (X11, fontconfig, GL), GTK3 for the
  # file dialog without xdg-desktop-portal, and libmpv (see postPatch)
  runtimeDeps = [
    fontconfig
    gtk3
    libGL
    libice
    libsm
    libx11
    libxcursor
    libxext
    libxi
    libxrandr
    (lib.getLib mpv-unwrapped)
  ];

  makeWrapperArgs = [
    "--prefix"
    "PATH"
    ":"
    (lib.makeBinPath [
      ffmpeg
      tesseract'
    ])
  ];

  postInstall = ''
    install -Dm644 installer/flatpak/dk.nikse.subtitleedit.desktop -t $out/share/applications
    install -Dm644 installer/flatpak/dk.nikse.subtitleedit.metainfo.xml -t $out/share/metainfo
    install -Dm644 src/ui/Assets/SE.png $out/share/icons/hicolor/256x256/apps/dk.nikse.subtitleedit.png
    for size in 16 24 32 48 64 128; do
      install -Dm644 installer/flatpak/icons/dk.nikse.subtitleedit-$size.png \
        $out/share/icons/hicolor/''${size}x''${size}/apps/dk.nikse.subtitleedit.png
    done
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Subtitle editor";
    longDescription = ''
      With Subtitle Edit you can easily adjust a subtitle if it is out of sync with
      the video in several different ways. You can also use it for making
      new subtitles from scratch (using the time-line /waveform/spectrogram)
      or for translating subtitles.
    '';
    homepage = "https://github.com/SubtitleEdit/subtitleedit";
    changelog = "https://github.com/SubtitleEdit/subtitleedit/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
    sourceProvenance = with lib.sourceTypes; [
      fromSource
      binaryNativeCode # SkiaSharp/HarfBuzzSharp native libraries from NuGet
    ];
    mainProgram = "SubtitleEdit";
    maintainers = with lib.maintainers; [ gaulent ];
  };
})
