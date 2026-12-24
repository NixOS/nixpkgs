{
  stdenvNoCC,
  lib,
  vscode-utils,
  ty,
  vscode-extension-update-script,
}:

vscode-utils.buildVscodeMarketplaceExtension {
  mktplcRef =
    let
      sources = {
        "x86_64-linux" = {
          arch = "linux-x64";
          hash = "sha256-JQtrHBkLncuncSQGQ6K3gyskTBK29pyB6XNUkDZDWA0=";
        };
        "aarch64-linux" = {
          arch = "linux-arm64";
          hash = "sha256-uw/uBHbk09DEeu0rECMXVULjEPw9QYVk1NMTKkjiZAw=";
        };
        "aarch64-darwin" = {
          arch = "darwin-arm64";
          hash = "sha256-tJWtJ/3ga9Xd4E4yUtXnCdwoina/GXkpJaox2t9cSN0=";
        };
      };
    in
    {
      name = "ty";
      publisher = "astral-sh";
      version = "2026.132.0";
    }
    // sources.${stdenvNoCC.hostPlatform.system}
      or (throw "Unsupported system ${stdenvNoCC.hostPlatform.system}");

  postInstall = ''
    test -x "$out/$installPrefix/bundled/libs/bin/ty" || {
      echo "Replacing the bundled ty binary failed, because 'bundled/libs/bin/ty' is missing."
      echo "Update the package to the match the new path/behavior."
      exit 1
    }
    ln -sf ${lib.getExe ty} "$out/$installPrefix/bundled/libs/bin/ty"
  '';

  passthru.updateScript = vscode-extension-update-script { };

  meta = {
    license = lib.licenses.mit;
    changelog = "https://marketplace.visualstudio.com/items/astral-sh.ty/changelog";
    description = "Visual Studio Code extension with support for the ty type checker and language server";
    downloadPage = "https://marketplace.visualstudio.com/items?itemName=astral-sh.ty";
    homepage = "https://github.com/astral-sh/ty-vscode";
    platforms = [
      "aarch64-linux"
      "aarch64-darwin"
      "x86_64-linux"
    ];
    maintainers = [ lib.maintainers.thegu5 ];
  };
}
