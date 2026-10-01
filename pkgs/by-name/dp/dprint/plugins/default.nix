{
  lib,
  fetchurl,
  stdenv,
  dprint,
  writableTmpDirAsHomeHook,
  callPackage,
}:
let
  pluginsData = builtins.fromJSON (builtins.readFile ./plugins.json);

  mkDprintPlugin =
    {
      url,
      hash,
      pname,
      version,
      description,
      initConfig,
      updateUrl,
      license ? lib.licenses.mit,
      maintainers ? [ lib.maintainers.phanirithvij ],
    }:
    stdenv.mkDerivation (finalAttrs: {
      inherit pname version;
      src = fetchurl { inherit url hash; };
      dontUnpack = true;
      meta = {
        inherit description license maintainers;
      };
      /*
        in the dprint configuration
        dprint expects a plugin path to end with .wasm extension

        for auto update with nixpkgs-update to work
        we cannot have .wasm extension at the end in the nix store path
      */
      buildPhase = ''
        mkdir -p $out
        cp $src $out/plugin.wasm
      '';
      doInstallCheck = true;
      nativeInstallCheckInputs = [
        dprint
        writableTmpDirAsHomeHook
      ];
      # Prevent schema unmatching errors
      # See https://github.com/NixOS/nixpkgs/pull/369415#issuecomment-2566112144 for detail
      installCheckPhase = ''
        runHook preInstallCheck

        mkdir empty && cd empty
        dprint check --allow-no-files --config-discovery=false --plugins "$out/plugin.wasm"

        runHook postInstallCheck
      '';
      passthru = {
        updateScript = ./update-plugins.py;
        inherit initConfig updateUrl;
      };
    });

  mkDprintPluginFromJson =
    {
      pname,
      ...
    }@args:
    let
      data = pluginsData.${pname} or (throw "Plugin ${pname} not found in plugins.json");
      pos = builtins.unsafeGetAttrPos "pname" args;
    in
    (mkDprintPlugin {
      inherit pname;
      inherit (data)
        url
        hash
        version
        description
        initConfig
        updateUrl
        ;
    }).overrideAttrs
      (_: { inherit pos; } // removeAttrs args [ "pname" ]);

  inherit (lib)
    filterAttrs
    mapAttrs'
    nameValuePair
    removeSuffix
    ;

  files = filterAttrs (
    name: type: type == "regular" && name != "default.nix" && lib.hasSuffix ".nix" name
  ) (builtins.readDir ./.);

  plugins = mapAttrs' (
    name: _:
    nameValuePair (removeSuffix ".nix" name) (
      callPackage (./. + "/${name}") { mkDprintPlugin = mkDprintPluginFromJson; }
    )
  ) files;

  # Expects a function that receives the dprint plugin set as an input
  # and returns a list of plugins
  # Example:
  # pkgs.dprint-plugins.getPluginList (plugins: [
  #   plugins.dprint-plugin-toml
  #   (pkgs.callPackage ./dprint/plugins/sample.nix {})
  # ]
  getPluginList = cb: map (p: "${p}/plugin.wasm") (cb plugins);
in
plugins // { inherit mkDprintPlugin getPluginList; }
