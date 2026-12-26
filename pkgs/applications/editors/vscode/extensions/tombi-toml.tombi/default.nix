{
  stdenv,
  lib,
  vscode-utils,
}:

let
  supported = {
    x86_64-linux = {
      hash = "sha256-W2vBSymyQPRId9XM9ze445TYK5nXebHo8RoaEynE9Lo=";
      arch = "linux-x64";
    };
    aarch64-linux = {
      hash = "sha256-KYyQlR352sjx/Z8O3Yu3JeDhVCuxMa0xjYkpcD7t1RY=";
      arch = "linux-arm64";
    };
    aarch64-darwin = {
      hash = "sha256-cLCSHVkysAelTEjfcWqWVt0NUiCRPD+lZ/GTC+KQygg=";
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
    version = "1.12.0";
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
