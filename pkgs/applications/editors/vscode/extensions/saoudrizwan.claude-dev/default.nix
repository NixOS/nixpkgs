{
  lib,
  vscode-utils,
}:

vscode-utils.buildVscodeMarketplaceExtension (finalAttrs: {
  mktplcRef = {
    name = "claude-dev";
    publisher = "saoudrizwan";
    version = "4.1.30";
    hash = "sha256-c/OXf/8HRiOcTRCE0lFo54t9l3fP8BTHJujOziub7Ic=";
  };

  meta = {
    description = "Autonomous coding agent for VS Code";
    longDescription = ''
      Creates and edits files, runs commands, and uses the browser, asking
      permission at each step.
    '';
    homepage = "https://cline.bot";
    downloadPage = "https://marketplace.visualstudio.com/items?itemName=saoudrizwan.claude-dev";
    changelog = "https://github.com/cline/cline/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    sourceProvenance = with lib.sourceTypes; [ binaryBytecode ];
    maintainers = with lib.maintainers; [ iamanaws ];
  };
})
