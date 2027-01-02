{
  lib,
  fetchurl,
  stdenvNoCC,

  unzip,
}:

let

  manifest = lib.importTOML ./manifest.toml;

  packScheme =
    variantName: srcSpec:
    stdenvNoCC.mkDerivation (finalAttrs: {
      pname = "rime-wanxiang-${variantName}";
      inherit (manifest) version;

      src = fetchurl srcSpec;

      nativeBuildInputs = [
        unzip
      ];

      sourceRoot = ".";

      installPhase = ''
        runHook preInstall

        rm -rf AGENTS.md README.md custom

        mv default.yaml wanxiang_suggested_default.yaml

        mkdir -p $out/share
        cp -r . $out/share/rime-data

        runHook postInstall
      '';

      passthru.variants = variants;

      meta = {
        description = "Feature-rich pinyin schema for Rime (variant `${variantName}`)";
        longDescription = ''
          万象拼音 is a 全拼 and 双拼 input schema for Rime based on
          [万象 dictionaries and grammar models](https://github.com/amzxyz/RIME-LMDG),
          supporting traditional shuangpin as well as tonal schemata such as 自然龙 and 龙码.

          This package builds for the `${variantName}` variant of 万象拼音.
          Access the `variants` attribute for other variants.

          The schema requires to work the grammar model `wanxiang-lts-zh-hans.gram`.
          However, this file is
          [released](https://github.com/amzxyz/RIME-LMDG/releases/tag/LTS)
          by carelessly overriding the old versions (see the
          [discussion](https://github.com/amzxyz/RIME-LMDG/issues/22)).
          So we can't pack it into Nixpkgs, which demands reproducibility.
          You have to download it yourself and place it in the user directory of Rime.

          The upstream `default.yaml` is included as `wanxiang_suggested_default.yaml`.
          To enable it, please modify your `default.custom.yaml` as such:

          ```yaml
          patch:
            __include: wanxiang_suggested_default:/
          ```
        '';
        homepage = "https://github.com/amzxyz/rime-wanxiang";
        downloadPage = "https://github.com/amzxyz/rime-wanxiang/releases";
        changelog = "https://github.com/amzxyz/rime-wanxiang/releases/tag/v${finalAttrs.version}";
        license = lib.licenses.cc-by-40;
        maintainers = with lib.maintainers; [ rc-zb ];
        platforms = lib.platforms.all;
      };
    });

  variants = builtins.mapAttrs packScheme manifest.sources;

in

variants.base.overrideAttrs (
  final: prev: {
    passthru = prev.passthru // {
      tests = variants;
      updateScript = {
        command = ./update.py;
        attrPath = "rime-wanxiang";
        supportedFeatures = [ "commit" ];
      };
    };
  }
)
