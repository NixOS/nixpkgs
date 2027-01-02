{
  lib,
  vscode-utils,
}:

vscode-utils.buildVscodeMarketplaceExtension {
  mktplcRef = {
    name = "vscode-versionlens";
    publisher = "pflannery";
    version = "1.30.0";
    hash = "sha256-nk2Ri9D0C2HEfwSfbuur/YiDS7F7tzBV5moE96F+uao=";
  };

  meta = {
    description = "Shows the latest version for each package using code lens";
    downloadPage = "https://marketplace.visualstudio.com/items?itemName=pflannery.vscode-versionlens";
    homepage = "https://gitlab.com/versionlens/vscode-versionlens";
    license = lib.licenses.isc;
    maintainers = with lib.maintainers; [ AlexAntonik ];
  };
}
