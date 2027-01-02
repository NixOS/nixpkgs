{
  appimageTools,
  buildFHSEnv,
  fetchurl,
  lib,
  nix-update-script,
  writeShellScript,
}:

let
  # The MCP client starts the bundled launcher outside the desktop wrapper.
  mcpRuntime = buildFHSEnv (
    appimageTools.defaultFhsEnvArgs
    // {
      name = "paperweight-mcp-runtime";
      runScript = writeShellScript "paperweight-mcp-run" ''
        exec "$@"
      '';
    }
  );
in
appimageTools.wrapAppImage (finalAttrs: {
  pname = "paperweight";
  version = "1.2.1";

  src = fetchurl {
    url = "https://github.com/wslyvh/paperweight/releases/download/v${finalAttrs.version}/Paperweight-${finalAttrs.version}.AppImage";
    hash = "sha256-/3cvSPvW8jznNx3rLiBK6ARA0rc28p5AMn31fFMIibA=";
  };

  contents = appimageTools.extract {
    inherit (finalAttrs) pname version src;
    postExtract = ''
      launcher="$out/resources/paperweight-mcp"
      chmod u+w "$launcher"
      substituteInPlace "$launcher" \
        --replace-fail 'exec "$PAPERWEIGHT_EXECUTABLE" "$@"' \
        'exec ${mcpRuntime}/bin/paperweight-mcp-runtime "$PAPERWEIGHT_EXECUTABLE" "$@"'
    '';
  };

  extraInstallCommands = ''
    install -Dm444 "${finalAttrs.contents}/email.paperweight.desktop" \
      "$out/share/applications/email.paperweight.desktop"
    substituteInPlace "$out/share/applications/email.paperweight.desktop" \
      --replace-fail 'Exec=AppRun %U' 'Exec=paperweight %U'
    install -Dm444 "${finalAttrs.contents}/usr/share/icons/hicolor/512x512/apps/paperweight.png" \
      "$out/share/icons/hicolor/512x512/apps/paperweight.png"
  '';

  passthru = {
    inherit (finalAttrs) contents src;
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Scans your inbox to map your digital footprint";
    homepage = "https://www.paperweight.email/";
    license = lib.licenses.mit;
    mainProgram = "paperweight";
    maintainers = [ lib.maintainers.wslyvh ];
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})
