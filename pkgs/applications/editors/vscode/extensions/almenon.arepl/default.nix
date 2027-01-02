{
  lib,
  vscode-utils,
}:
vscode-utils.buildVscodeMarketplaceExtension {
  mktplcRef = {
    name = "arepl";
    publisher = "almenon";
    version = "3.0.1";
    hash = "sha256-+Gvd57GLEL5syCJGGRc5rWZdzzpqYC51uN/KALMlFiI=";
  };

  meta = {
    description = "Preferred dark/light themes by John Papa";
    downloadPage = "https://marketplace.visualstudio.com/items?itemName=almenon.arepl";
    homepage = "https://github.com/Almenon/AREPL-vscode";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.therobot2105 ];
  };
}
