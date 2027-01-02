{
  stdenv,
  lib,
  vscode-utils,
}:

let
  supported = {
    x86_64-linux = {
      hash = "sha256-5gtDbK601/GYEFAC+V7mq/4nc5AqzVLIR8RvNoJExxo=";
      arch = "linux-x64";
    };
    aarch64-linux = {
      hash = "sha256-XXCwYFzSt0aBSdUA+gNpPVdD1f/rNY0SNivabYTOYLM=";
      arch = "linux-arm64";
    };
    aarch64-darwin = {
      hash = "sha256-kNUl7aOceoo/bxBz9xsoAYPYQaKUx7Ft9sJOZopG9LE=";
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
    version = "1.12.10";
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
