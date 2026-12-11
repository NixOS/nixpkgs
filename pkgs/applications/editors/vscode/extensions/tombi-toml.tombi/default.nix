{
  stdenv,
  lib,
  vscode-utils,
}:

let
  supported = {
    x86_64-linux = {
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
      hash = "sha256-Og7X6sGSdK4yofZScKVaSu5ZOMxLjiyteZRTaLrNQyQ=";
      arch = "linux-x64";
    };
    aarch64-linux = {
      hash = "sha256-G8QsXe0ikbnLO1qGsYeHyKHnpio8rTfrVPwPLytakJY=";
      arch = "linux-arm64";
    };
    aarch64-darwin = {
      hash = "sha256-WSqq71dddh7VggTPUCkJF1z5GfzUvLCN4fNTYtGNDE4=";
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
      hash = "sha256-W2vBSymyQPRId9XM9ze445TYK5nXebHo8RoaEynE9Lo=";
      arch = "linux-x64";
    };
    aarch64-linux = {
      hash = "sha256-KYyQlR352sjx/Z8O3Yu3JeDhVCuxMa0xjYkpcD7t1RY=";
      arch = "linux-arm64";
    };
    aarch64-darwin = {
      hash = "sha256-cLCSHVkysAelTEjfcWqWVt0NUiCRPD+lZ/GTC+KQygg=";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
      hash = "sha256-Og7X6sGSdK4yofZScKVaSu5ZOMxLjiyteZRTaLrNQyQ=";
      arch = "linux-x64";
    };
    aarch64-linux = {
      hash = "sha256-G8QsXe0ikbnLO1qGsYeHyKHnpio8rTfrVPwPLytakJY=";
      arch = "linux-arm64";
    };
    aarch64-darwin = {
      hash = "sha256-WSqq71dddh7VggTPUCkJF1z5GfzUvLCN4fNTYtGNDE4=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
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
<<<<<<< HEAD
<<<<<<< HEAD
    version = "1.11.4";
=======
<<<<<<< HEAD
    version = "1.11.4";
=======
    version = "1.12.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    version = "1.12.0";
=======
    version = "1.11.4";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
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
