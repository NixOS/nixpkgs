{
  lib,
  vscode-utils,
}:

vscode-utils.buildVscodeMarketplaceExtension {
  mktplcRef = {
    publisher = "google";
    name = "selinux-policy-languages";
    version = "0.1.0";
    hash = "sha256-keLfXZyyn6pTzYIE4ky8m1JQb0BtztIBRKGh1sEe9Y4=";
  };

  meta = {
    changelog = "https://github.com/google/selinux-policy-languages/blob/HEAD/CHANGELOG.md";
    description = "Visual Studio Code extension providing syntax highlighting for the SELinux kernel policy language and Common Intermediate Language (CIL)";
    downloadPage = "https://marketplace.visualstudio.com/items?itemName=google.selinux-policy-languages";
    homepage = "https://github.com/google/selinux-policy-languages";
    license = lib.licenses.asl20;
    maintainers = [ ];
  };
}
