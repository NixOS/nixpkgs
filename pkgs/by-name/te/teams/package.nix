{
  lib,
  stdenvNoCC,
  fetchurl,
  xar,
  pbzx,
  cpio,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "teams";
  version = "26304.1206.5384.1209";

  src = fetchurl {
    url = "https://statics.teams.cdn.office.net/production-osx/${finalAttrs.version}/MicrosoftTeams.pkg";
    hash = "sha256-UjwXOULxN134wo/pchcRMTy1ZFYlehgCU6gL8ndIvoM=";
  };

  nativeBuildInputs = [
    xar
    pbzx
    cpio
  ];

  strictDeps = true;
  sourceRoot = ".";
  unpackPhase = ''
    runHook preUnpack
    xar -xf "$src"
    runHook postUnpack
  '';

  dontPatch = true;
  dontConfigure = true;
  dontBuild = true;
  # Preserve the vendor's Developer ID signature and notarized bundle.
  dontFixup = true;

  installPhase = ''
    runHook preInstall

    install -d "$out/Applications" "$out/bin"
    pbzx -n MicrosoftTeams_app.pkg/Payload | cpio -idm -D "$out/Applications"
    test -x "$out/Applications/Microsoft Teams.app/Contents/MacOS/MSTeams"
    ln -s "$out/Applications/Microsoft Teams.app/Contents/MacOS/MSTeams" "$out/bin/teams"

    runHook postInstall
  '';

  passthru.updateScript = [
    ./update.sh
    finalAttrs.version
  ];

  meta = {
    description = "Microsoft Teams";
    homepage = "https://teams.microsoft.com";
    downloadPage = "https://teams.microsoft.com/downloads";
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    license = lib.licenses.unfree;
    maintainers = with lib.maintainers; [ tricktron ];
    platforms = [ "aarch64-darwin" ];
    mainProgram = "teams";
    mainDarwinApp = "Microsoft Teams.app";
  };
})
