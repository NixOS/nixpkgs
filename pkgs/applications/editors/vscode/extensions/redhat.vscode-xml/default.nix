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
          hash = "sha256-gtvQdWmaPlfWQbWpodK2X7Z+dCzvK7N9dE4qpjeFpGo=";
        };
        "aarch64-linux" = {
          arch = "linux-arm64";
          hash = "sha256-SBw1+qjZYPE0J8FZwn2sHiRhMlR52nLU1+MLAkW06c4=";
        };
        "aarch64-darwin" = {
          arch = "darwin-arm64";
          hash = "sha256-x3a0/JKAu8Fev03gW5w7beN7PWW3BLefZVegiVySwEE=";
        };
      };
    in
    {
      publisher = "redhat";
      name = "vscode-xml";
      version = "0.30.0";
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
