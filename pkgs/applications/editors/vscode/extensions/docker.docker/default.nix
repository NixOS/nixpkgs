{
  stdenv,
  lib,
  vscode-utils,
}:

let
  supported = {
    x86_64-linux = {
      hash = "sha256-tJYg0HXRJUkczDHhv83n6iYVwL1FugZUqwkYgUHIfMs=";
      arch = "linux-x64";
    };
    aarch64-linux = {
      hash = "sha256-/58ECcIkpWS/3XsDRJMH2rulqlk9U7x+h++g41Lp7LA=";
      arch = "linux-arm64";
    };
    aarch64-darwin = {
      hash = "sha256-bo3RhfIh/2fX10pyJG1ZwJmTTlDejE+supcziKYkD6s=";
      arch = "darwin-arm64";
    };
  };

  base =
    supported.${stdenv.hostPlatform.system}
      or (throw "unsupported platform ${stdenv.hostPlatform.system}");

in
vscode-utils.buildVscodeMarketplaceExtension {
  mktplcRef = base // {
    publisher = "docker";
    name = "docker";
    version = "0.19.2";
  };

  meta = {
    description = "Official Docker DX (Developer Experience) extension. Edit smarter, ship faster with an enhanced Docker-development experience.";
    downloadPage = "https://marketplace.visualstudio.com/items?itemName=docker.docker";
    homepage = "https://github.com/docker/vscode-extension#readme";
    changelog = "https://marketplace.visualstudio.com/items/docker.docker/changelog";
    license = lib.licenses.asl20;
    platforms = builtins.attrNames supported;
    maintainers = [ lib.maintainers.kozm9000 ];
  };
}
