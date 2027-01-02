{
  buildDotnetModule,
  fetchFromGitHub,
  dotnetCorePackages,
  copyDesktopItems,
  makeDesktopItem,
  lib,
  runCommandLocal,
}:
let
  version = "6.11";

  src = fetchFromGitHub {
    owner = "retrospy";
    repo = "RetroSpy";
    rev = "v${version}";
    hash = "sha256-EXw60Q4GQ6wJr2G7vjmhwv6Fx8PoLnKlGGuogYkYZ60=";
  };

  executables = [
    "RetroSpy"
    "GBPemu"
    "GBPUpdater"
    "UsbUpdater"
  ];

  retrospy-icons = runCommandLocal "retrospy-icons" { } ''
    mkdir -p $out/share/retrospy
    ${builtins.concatStringsSep "\n" (
      map (e: "cp ${src}/${e}.ico $out/share/retrospy/${e}.ico") executables
    )}
  '';
in
buildDotnetModule {
  pname = "retrospy";
  inherit version;

  inherit src;

  nativeBuildInputs = [
    copyDesktopItems
  ];

  postPatch = ''
    substituteInPlace \
      RetroSpyX/RetroSpyX.csproj \
      GBPemuX/GBPemuX.csproj \
      GBPUpdaterX2/GBPUpdaterX2.csproj \
      UsbUpdaterX2/UsbUpdaterX2.csproj \
      --replace-fail '<TargetFramework>net8.0</' '<TargetFramework>net10.0</'
  '';

  projectFile = [
    "RetroSpyX/RetroSpyX.csproj"
    "GBPemuX/GBPemuX.csproj"
    "GBPUpdaterX2/GBPUpdaterX2.csproj"
    "UsbUpdaterX2/UsbUpdaterX2.csproj"
  ];

  dotnet-sdk = dotnetCorePackages.sdk_10_0;
  dotnet-runtime = dotnetCorePackages.aspnetcore_10_0;

  nugetDeps = ./deps.json;

  inherit executables;

  passthru.updateScript = ./update.sh;

  desktopItems = map (
    e:
    (makeDesktopItem {
      name = e;
      exec = e;
      icon = "${retrospy-icons}/share/retrospy/${e}.ico";
      desktopName = "${e}";
      categories = [ "Utility" ];
      startupWMClass = e;
    })
  ) executables;

  meta = {
    description = "Live controller viewer for Nintendo consoles as well as many other retro consoles and computers";
    homepage = "https://retro-spy.com/";
    changelog = "https://github.com/retrospy/RetroSpy/releases/tag/${src.rev}";
    license = lib.licenses.gpl3;
    maintainers = [ lib.maintainers.naxdy ];
    platforms = lib.platforms.linux;
    mainProgram = "RetroSpy";
  };
}
