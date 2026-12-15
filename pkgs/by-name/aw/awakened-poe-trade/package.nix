{
  lib,
  fetchurl,
  appimageTools,
  makeWrapper,
  libxtst,
  libxt,
  nix-update-script,
  commandLineArgs ? [ ],
}:

appimageTools.wrapType2 (finalAttrs: {
  pname = "awakened-poe-trade";
  version = "3.30.103";

  src = fetchurl {
    url = "https://github.com/SnosMe/awakened-poe-trade/releases/download/v${finalAttrs.version}/Awakened-PoE-Trade-${finalAttrs.version}.AppImage";
    hash = "sha256-8O6uWAjkNuTM224U8tnAST84Pa7GHTNqsUjdY5KbBlI=";
  };

  extraPkgs = _: [
    libxtst
    libxt
  ];

  nativeBuildInputs = [ makeWrapper ];

  extraInstallCommands = ''
    mkdir -p $out/share/applications
    cp -a ${finalAttrs.contents}/awakened-poe-trade.desktop $out/share/applications/
    cp -a ${finalAttrs.contents}/usr/share/icons $out/share

    substituteInPlace $out/share/applications/awakened-poe-trade.desktop \
      --replace-fail 'Exec=AppRun' 'Exec=awakened-poe-trade ${lib.escapeShellArgs commandLineArgs}'

    ${lib.optionalString (commandLineArgs != [ ]) ''
      wrapProgram $out/bin/awakened-poe-trade \
        --add-flags ${lib.escapeShellArgs commandLineArgs}
    ''}
  '';

  passthru = {
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Path of Exile trading app for price checking";
    homepage = "https://github.com/SnosMe/awakened-poe-trade";
    changelog = "https://github.com/SnosMe/awakened-poe-trade/releases/tag/v${finalAttrs.version}";
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      mreichardt95
    ];
    platforms = with lib.platforms; linux;
    mainProgram = "awakened-poe-trade";
    # Upstream bundles an EOL Electron and only supports the AppImage on Linux.
    # Nixpkgs' Electron can't be used: 41-43 break the overlay's input
    # passthrough, and 44+ removed the sync clipboard API that price-check needs.
    # Switch back to nixpkgs `electron` once upstream moves to a supported version.
    # https://github.com/SnosMe/awakened-poe-trade/issues/1970
    knownVulnerabilities = [
      "Uses vendored Electron 40.10.6, which is EOL"
    ];
  };
})
