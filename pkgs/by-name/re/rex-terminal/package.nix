{
  lib,
  stdenvNoCC,
  fetchurl,
  undmg,
  rex-server,
  writeShellApplication,
  common-updater-scripts,
  curl,
  gitMinimal,
  xmlstarlet,
}:

let
  appVersion = lib.versions.pad 3;
  dmgVersion = version: "${appVersion version}-${lib.last (lib.splitVersion version)}";
  releaseBase = "https://blob.superlogical.com/public/rex-app/stable";
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "rex-terminal";
  version = "1.0.2.2522";

  src = fetchurl {
    url = "${releaseBase}/Rex-${dmgVersion finalAttrs.version}.dmg";
    hash = "sha256-PaYTcPZx25odogBC5N58baJo9bFQWD9DI1iiWbfkgh0=";
  };

  __structuredAttrs = true;
  strictDeps = true;
  nativeBuildInputs = [ undmg ];
  sourceRoot = finalAttrs.meta.mainDarwinApp;

  dontConfigure = true;
  dontBuild = true;
  # Keep the application and its embedded server signed as shipped
  dontFixup = true;

  installPhase = ''
    runHook preInstall

    app="$out/Applications/${finalAttrs.meta.mainDarwinApp}"
    mkdir -p "$app" "$out/bin" "$out/share"
    cp -R . "$app"
    ln -s "${finalAttrs.passthru.terminfo}/share/terminfo" "$out/share/terminfo"

    cat > "$out/bin/rex-terminal" <<EOF
    #!${stdenvNoCC.shell}
    exec /usr/bin/open -a "$app" --args "\$@"
    EOF
    chmod +x "$out/bin/rex-terminal"

    runHook postInstall
  '';

  passthru.terminfo = rex-server.terminfo;
  passthru.updateScript = lib.getExe (writeShellApplication {
    name = "rex-terminal-update";
    runtimeInputs = [
      common-updater-scripts
      curl
      gitMinimal
      xmlstarlet
    ];
    text = ''
      cd "$(git rev-parse --show-toplevel)"
      url=$(curl -fsSL --proto '=https' '${releaseBase}/appcast.xml' |
        xmlstarlet sel -t -v '/rss/channel/item[1]/enclosure/@url')
      if [[ ! "$url" =~ ^"${releaseBase}/Rex-"([0-9]+\.[0-9]+\.[0-9]+)-([0-9]+)\.dmg$ ]]; then
        printf 'Unexpected Rex DMG URL: %s\n' "$url" >&2
        exit 1
      fi
      update-source-version rex-terminal "''${BASH_REMATCH[1]}.''${BASH_REMATCH[2]}" --system=aarch64-darwin
    '';
  });

  meta = {
    description = "Native terminal emulator and multiplexer client for macOS";
    homepage = "https://www.superlogical.com/rex";
    changelog = "${finalAttrs.meta.homepage}/changelog#mac-${appVersion finalAttrs.version}";
    license = lib.licenses.unfree;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    maintainers = with lib.maintainers; [ _4evy ];
    platforms = lib.platforms.darwin;
    mainProgram = "rex-terminal";
    mainDarwinApp = "Rex.app";
  };
})
