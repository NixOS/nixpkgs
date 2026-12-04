{
  lib,
  vscode-utils,
}:

vscode-utils.buildVscodeMarketplaceExtension {
  mktplcRef = {
    name = "quarto";
    publisher = "quarto";
    version = "1.140.0";
    hash = "sha256-BbZ3ukiQDbW4wtr9Spbk/xZUURepRbRV/BkWEtCD7SI=";
  };
  meta = {
    changelog = "https://marketplace.visualstudio.com/items/quarto.quarto/changelog";
    description = "Visual Studio Code extension for the Quarto scientific and technical publishing system";
    downloadPage = "https://marketplace.visualstudio.com/items?itemName=quarto.quarto";
    homepage = "https://github.com/quarto-dev/quarto/tree/main/apps/vscode";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ maj0e ];
  };
}
