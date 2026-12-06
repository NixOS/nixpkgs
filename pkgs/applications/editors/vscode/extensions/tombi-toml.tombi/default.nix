{
  stdenv,
  lib,
  vscode-utils,
}:

let
  supported = {
    x86_64-linux = {
      hash = "sha256-Og7X6sGSdK4yofZScKVaSu5ZOMxLjiyteZRTaLrNQyQ=";
      arch = "linux-x64";
    };
    aarch64-linux = {
      hash = "sha256-G8QsXe0ikbnLO1qGsYeHyKHnpio8rTfrVPwPLytakJY=";
      arch = "linux-arm64";
    };
    aarch64-darwin = {
      hash = "sha256-WSqq71dddh7VggTPUCkJF1z5GfzUvLCN4fNTYtGNDE4=";
      arch = "darwin-arm64";
    };
  };

  base =
    supported.${stdenv.hostPlatform.system}
      or (throw "unsupported platform ${stdenv.hostPlatform.system}");

in

vscode-utils.buildVscodeMarketplaceExtension {
  mktplcRef = base // {
    name = "tombi";
    publisher = "tombi-toml";
    version = "1.11.4";
  };
  meta = {
    description = "TOML Language Server";
    downloadPage = "https://marketplace.visualstudio.com/items?itemName=tombi-toml.tombi";
    homepage = "https://tombi-toml.github.io/tombi/";
    license = lib.licenses.mit;
    platforms = builtins.attrNames supported;
    maintainers = [ lib.maintainers.m0nsterrr ];
  };
}
