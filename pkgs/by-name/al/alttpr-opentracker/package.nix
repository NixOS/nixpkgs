{
  lib,
  stdenv,
  buildDotnetModule,
  fetchFromGitHub,
  autoPatchelfHook,
  wrapGAppsHook3,
  dotnetCorePackages,
  fontconfig,
  gtk3,
  icu,
  libkrb5,
  libunwind,
  openssl,
  xinput,
  libxi,
  libx11,
  libsm,
  libice,
}:
buildDotnetModule rec {
  pname = "opentracker";
  version = "1.8.7-pre-unstable-2026-02-19";

  src = fetchFromGitHub {
    owner = "trippsc2";
    repo = "opentracker";
    rev = "2f5e05b1b5b09005d741257105118e32f163a873";
    hash = "sha256-L1DBnJa8V2W+GsnvfYui5R62UAlCC/LcREYxctMVbDQ=";
  };

  dotnet-sdk = dotnetCorePackages.sdk_10_0;

  nugetDeps = ./deps.json;

  projectFile = "src/OpenTracker/OpenTracker.csproj";
  executables = [ "OpenTracker" ];

  nativeBuildInputs = [
    autoPatchelfHook
    wrapGAppsHook3
  ];

  buildInputs = [
    (lib.getLib stdenv.cc.cc)
    fontconfig
    gtk3
    icu
    libkrb5
    libunwind
    openssl
  ];

  runtimeDeps = [
    gtk3
    openssl
    xinput
    libice
    libsm
    libx11
    libxi
  ];

  autoPatchelfIgnoreMissingDeps = [
    "libc.musl-x86_64.so.1"
    "libintl.so.8"
  ];

  meta = {
    description = "Tracking application for A Link to the Past Randomizer";
    homepage = "https://github.com/trippsc2/OpenTracker";
    sourceProvenance = with lib.sourceTypes; [
      fromSource
      # deps
      binaryBytecode
      binaryNativeCode
    ];
    license = lib.licenses.mit;
    maintainers = [ ];
    mainProgram = "OpenTracker";
    platforms = [ "x86_64-linux" ];
  };
}
