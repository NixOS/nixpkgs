{
  lib,
  stdenvNoCC,
  fetchurl,
  undmg,

  # Install check
  versionCheckHook,
  writeShellScript,
  re-plistbuddy,

  # passthru
  writeShellApplication,
  curl,
  cacert,
  common-updater-scripts,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "dictator";
  # CFBundleVersion; the marketing version stays at "1.0" between builds
  version = "5055";

  src = fetchurl {
    url = "https://osx.telegram.org/updates/Dictator-${finalAttrs.version}.dmg";
    hash = "sha256-0Kc94WXQlLdsGVPaxzkGlDnaXi9rVdWmoCqtJHV9HOc=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  sourceRoot = ".";

  nativeBuildInputs = [ undmg ];

  installPhase = ''
    runHook preInstall

    mkdir -p $out/Applications $out/bin
    cp -R Dictator.app $out/Applications
    ln -s $out/Applications/Dictator.app/Contents/Helpers/dictator $out/bin/dictator

    runHook postInstall
  '';

  # Modifying the bundle would invalidate its signature, which Telegram checks
  dontFixup = true;

  doCheck = true;

  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgram = writeShellScript "version-check" ''
    ${lib.getExe' re-plistbuddy "PlistBuddy"} -c "Print :CFBundleVersion" "$1"
  '';
  versionCheckProgramArg = [ "${placeholder "out"}/Applications/Dictator.app/Contents/Info.plist" ];
  doInstallCheck = true;

  passthru.updateScript = lib.getExe (writeShellApplication {
    name = "dictator-update-script";
    runtimeInputs = [
      curl
      cacert
      undmg
      re-plistbuddy
      common-updater-scripts
    ];
    text = ''
      tmp=$(mktemp -d)
      trap 'rm -rf "$tmp"' EXIT
      curl -fsSL https://osx.telegram.org/updates/Dictator.dmg -o "$tmp/Dictator.dmg"
      (cd "$tmp" && undmg Dictator.dmg)
      version=$(PlistBuddy -c "Print :CFBundleVersion" "$tmp/Dictator.app/Contents/Info.plist")
      update-source-version dictator "$version"
    '';
  });

  meta = {
    description = "AI agent for Telegram for macOS that runs in an isolated Linux VM";
    homepage = "https://github.com/TelegramMessenger/Dictator";
    license = lib.licenses.mit;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    maintainers = with lib.maintainers; [ payaops ];
    mainProgram = "dictator";
    platforms = [ "aarch64-darwin" ];
  };
})
