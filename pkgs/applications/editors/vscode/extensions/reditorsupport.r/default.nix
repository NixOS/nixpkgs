{
  lib,
  writeShellScript,
  vscode-utils,
  jq,
  moreutils,
  languageserver ? rPackages.languageserver,
  rWrapper,
  radian,
  rPackages,
}:

let
  rWithLanguageServer = rWrapper.override { packages = [ languageserver ]; };
  preferPath =
    pkg: name:
    writeShellScript "${name}-path-first" ''
      if command -v ${lib.escapeShellArg name} > /dev/null 2>&1; then
        exec ${lib.escapeShellArg name} "$@"
      fi
      exec ${lib.escapeShellArg (lib.getExe' pkg name)} "$@"
    '';
  rPathFirst = preferPath rWithLanguageServer "R";
  radianPathFirst = preferPath radian "radian";
in
vscode-utils.buildVscodeMarketplaceExtension {
  mktplcRef = {
    name = "r";
    publisher = "reditorsupport";
    version = "3.6.0";
    hash = "sha256-dJWs7/jNeNoUcGY56qSdgAWmJ1U4cS9e/ObebA5Hm5U=";
  };
  nativeBuildInputs = [
    jq
    moreutils
  ];
  postInstall = ''
    cd "$out/$installPrefix"
    jq '.contributes.configuration.properties."r.rpath.mac".default = "${rPathFirst}"' package.json | sponge package.json
    jq '.contributes.configuration.properties."r.rpath.linux".default = "${rPathFirst}"' package.json | sponge package.json
    jq '.contributes.configuration.properties."r.rterm.mac".default = "${radianPathFirst}"' package.json | sponge package.json
    jq '.contributes.configuration.properties."r.rterm.linux".default = "${radianPathFirst}"' package.json | sponge package.json
  '';
  meta = {
    changelog = "https://marketplace.visualstudio.com/items/REditorSupport.r/changelog";
    description = "Visual Studio Code extension for the R programming language";
    downloadPage = "https://marketplace.visualstudio.com/items?itemName=REditorSupport.r";
    homepage = "https://github.com/REditorSupport/vscode-R";
    license = lib.licenses.mit;
    maintainers = [
      lib.maintainers.pandapip1
      lib.maintainers.ivyfanchiang
    ];
  };
}
