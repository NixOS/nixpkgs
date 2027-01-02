{
  lib,
  vscode-utils,
  writeShellScript,
  nix-update,
  vscode-extension-update,
}:

with vscode-utils;

let

  buildVscodeLanguagePack =
    {
      language,
      version ? "1.148.2026122615",
      hash,
    }:
    buildVscodeMarketplaceExtension {
      mktplcRef = {
        name = "vscode-language-pack-${language}";
        publisher = "MS-CEINTL";
        inherit version hash;
      };
      passthru.updateScript = lib.optionalAttrs (language == "fr") (
        writeShellScript "vscode-language-packs-update-script" ''
          ${lib.getExe vscode-extension-update} vscode-extensions.ms-ceintl.vscode-language-pack-fr --override-filename "pkgs/applications/editors/vscode/extensions/language-packs.nix"
          for lang in cs de es it ja ko pl pt-br qps-ploc ru tr zh-hans zh-hant; do
            ${lib.getExe nix-update} --version "skip" "vscode-extensions.ms-ceintl.vscode-language-pack-$lang" --override-filename "pkgs/applications/editors/vscode/extensions/language-packs.nix"
          done
        ''
      );
      meta = {
        license = lib.licenses.mit;
      };
    };
in

# See list of core language packs at https://github.com/Microsoft/vscode-loc
{
  # French
  vscode-language-pack-fr = buildVscodeLanguagePack {
    language = "fr";
    hash = "sha256-9E8qOP7HbOEGptpNIWEopFvNXaDPAPSV+CR3jEInLEU=";
  };
  # Italian
  vscode-language-pack-it = buildVscodeLanguagePack {
    language = "it";
    hash = "sha256-8hU67ACtkNMLkyIZbS4pdEYbeHd/JT2M1ra10FzXbwM=";
  };
  # German
  vscode-language-pack-de = buildVscodeLanguagePack {
    language = "de";
    hash = "sha256-MAO4H+b9pd9KByacB3zLMopAxbbAP7dmxhpSakJZlwM=";
  };
  # Spanish
  vscode-language-pack-es = buildVscodeLanguagePack {
    language = "es";
    hash = "sha256-9oUc1AIZTn5vU5ok48n5jt7gUcLUu6/P4gFy8LmPnYw=";
  };
  # Russian
  vscode-language-pack-ru = buildVscodeLanguagePack {
    language = "ru";
    hash = "sha256-yiIGh4+B5A9SuNNjqM1Kbyaq+9KFLTV1xkhgsPFzQkY=";
  };
  # Chinese (Simplified)
  vscode-language-pack-zh-hans = buildVscodeLanguagePack {
    language = "zh-hans";
    hash = "sha256-XNAoHp2uONoXZMmAiocJNIiHEKcbWAQfF96F5YsRuQE=";
  };
  # Chinese (Traditional)
  vscode-language-pack-zh-hant = buildVscodeLanguagePack {
    language = "zh-hant";
    hash = "sha256-wJD69RdXZ4638osTu75OgrTTt7uSKOpNXIuQQsBR6UM=";
  };
  # Japanese
  vscode-language-pack-ja = buildVscodeLanguagePack {
    language = "ja";
    hash = "sha256-2kaAIaY1eOC7Z9E+4jhbtBbTbwaCkFGQYZrAn1CE8XM=";
  };
  # Korean
  vscode-language-pack-ko = buildVscodeLanguagePack {
    language = "ko";
    hash = "sha256-ACRMteFgidwQtgaLDpYyVEXOdlAbObygWK++2dYFd8o=";
  };
  # Czech
  vscode-language-pack-cs = buildVscodeLanguagePack {
    language = "cs";
    hash = "sha256-NT6uSidWGdlJMuwMW8PIYndfffdz5RncdK/1UDZbEKk=";
  };
  # Portuguese (Brazil)
  vscode-language-pack-pt-br = buildVscodeLanguagePack {
    language = "pt-BR";
    hash = "sha256-usAGEYwgjLRCWXRjG6+c7Ecm2ezjIrog1BLCq3bbsyc=";
  };
  # Turkish
  vscode-language-pack-tr = buildVscodeLanguagePack {
    language = "tr";
    hash = "sha256-oIsbOUj3islk40gbIIuxLpg/jCmqn4GmCRlQzgM7Na4=";
  };
  # Polish
  vscode-language-pack-pl = buildVscodeLanguagePack {
    language = "pl";
    hash = "sha256-lTZN/eRqPpx9DH6ZdPLd/hY74ZIhSJe7CclF0qWTKU4=";
  };
  # Pseudo Language
  vscode-language-pack-qps-ploc = buildVscodeLanguagePack {
    language = "qps-ploc";
    hash = "sha256-KtnJueG94O1I7imZt3idFY3qHr+J2MOqr6bLzgj97dY=";
  };
}
