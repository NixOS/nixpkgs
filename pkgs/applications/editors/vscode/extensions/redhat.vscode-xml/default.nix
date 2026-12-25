{
  lib,
  stdenvNoCC,
  vscode-utils,
  vscode-extension-update-script,
}:

vscode-utils.buildVscodeMarketplaceExtension {
  mktplcRef =
    let
      sources = {
        "x86_64-linux" = {
          arch = "linux-x64";
          hash = "sha256-QPBUlPI4V3Rnw7E+rKK3IqLe/sIAX4zVXtPjZ3OvLAk=";
        };
        "aarch64-linux" = {
          arch = "linux-arm64";
          hash = "sha256-FrjOWRn5lSJDMGUZOZ4txBXYSAWbd+dKnD0Rpr2tEwY=";
        };
        "aarch64-darwin" = {
          arch = "darwin-arm64";
          hash = "sha256-xghkmjrRUMvOSZrQJafTiG6Xti+FAhkGAu3aSoVtFxM=";
        };
      };
    in
    {
      publisher = "redhat";
      name = "vscode-xml";
      version = "0.31.0";
    }
    // sources.${stdenvNoCC.hostPlatform.system} or { };

  passthru.updateScript = vscode-extension-update-script {
    extraArgs = [
      "--override-filename"
      "pkgs/applications/editors/vscode/extensions/redhat.vscode-xml/default.nix"
    ];
  };

  meta = {
    changelog = "https://marketplace.visualstudio.com/items/redhat.vscode-xml/changelog";
    description = "XML Language Support by Red Hat";
    downloadPage = "https://marketplace.visualstudio.com/items?itemName=redhat.vscode-xml";
    homepage = "https://github.com/redhat-developer/vscode-xml";
    maintainers = [ lib.maintainers.kiyotoko ];
    license = lib.licenses.epl20;
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
      "aarch64-darwin"
    ];
  };
}
