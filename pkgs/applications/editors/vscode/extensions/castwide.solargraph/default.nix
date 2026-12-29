{ lib, vscode-utils }:

vscode-utils.buildVscodeMarketplaceExtension {
  mktplcRef = {
    name = "solargraph";
    publisher = "castwide";
    version = "0.26.0";
    hash = "sha256-Jta5ZTBDHIFxYyBXdbM2MJBLPSyZWnD/qbMpoxpodhI=";
  };
  meta = {
    description = "Ruby language server featuring code completion, intellisense, and inline documentation";
    downloadPage = "https://marketplace.visualstudio.com/items?itemName=castwide.solargraph";
    homepage = "https://github.com/castwide/vscode-solargraph";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.bbenno ];
  };
}
