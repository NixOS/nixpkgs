{
  lib,
  fetchurl,
  vscode-utils,
}:

let
  version = "0.6.2";
in
vscode-utils.buildVscodeMarketplaceExtension {
  mktplcRef = {
    publisher = "jeanp413";
    name = "open-remote-ssh";
    inherit version;
  };

  # Not published on the Visual Studio Marketplace, only on Open VSX and GitHub releases.
  vsix = fetchurl {
    url = "https://github.com/jeanp413/open-remote-ssh/releases/download/v${version}/open-remote-ssh-${version}.vsix";
    hash = "sha256-DvlV63bVU2Y74W4noYFPpOyl+XYMvHyVh05IXH8zYkg=";
  };

  meta = {
    changelog = "https://github.com/jeanp413/open-remote-ssh/releases/tag/v${version}";
    description = "Visual Studio Code extension to use any remote machine with an SSH server as your development environment";
    downloadPage = "https://open-vsx.org/extension/jeanp413/open-remote-ssh";
    homepage = "https://github.com/jeanp413/open-remote-ssh";
    license = lib.licenses.mit;
    maintainers = [ ];
  };
}
