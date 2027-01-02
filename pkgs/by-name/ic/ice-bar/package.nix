{
  lib,
  stdenvNoCC,
  unzip,
  fetchurl,
  nix-update-script,
  rcodesign,
  xcbuild,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "ice-bar";
  version = "0.11.12";

  src = fetchurl {
    url = "https://github.com/jordanbaird/Ice/releases/download/${finalAttrs.version}/Ice.zip";
    hash = "sha256-13DoFZdWbdLSNj/rNQ+AjHqS42PflcUeSBQOsw5FLMk=";
  };

  sourceRoot = ".";

  nativeBuildInputs = [
    rcodesign
    unzip
    xcbuild
  ];

  dontFixup = true;

  installPhase = ''
    runHook preInstall

    app="$out/Applications/Ice.app"
    mkdir -p "$out/Applications"
    cp -R Ice.app "$app"

    plutil -insert SUEnableAutomaticChecks -bool NO "$app/Contents/Info.plist"
    rcodesign sign --shallow \
      --code-signature-flags hard \
      --code-signature-flags kill \
      --code-signature-flags runtime \
      "$app"

    runHook postInstall
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Powerful menu bar manager for macOS";
    homepage = "https://icemenubar.app/";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ _4evy ];
    platforms = lib.platforms.darwin;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
  };
})
