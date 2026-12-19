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
      version ? "1.148.2026121217",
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
    hash = "sha256-BOub3NLCFnCGOdLngGsJkvo4BeGQo/p+iBFE07Nv408=";
  };
  # Italian
  vscode-language-pack-it = buildVscodeLanguagePack {
    language = "it";
    hash = "sha256-5OGWFt1ivQZTSSR8JnEfM5GYWBe2KyGZUrkMdzAdkz0=";
  };
  # German
  vscode-language-pack-de = buildVscodeLanguagePack {
    language = "de";
    hash = "sha256-LxU9M23VPPZHKoDa7oIC6FTPqB3nmRm3DDVcv8em8d4=";
  };
  # Spanish
  vscode-language-pack-es = buildVscodeLanguagePack {
    language = "es";
    hash = "sha256-8/4VwSjNT8HVWN9bIgeRTxcsl1o7Grq/dgUTHouZuqQ=";
  };
  # Russian
  vscode-language-pack-ru = buildVscodeLanguagePack {
    language = "ru";
    hash = "sha256-GBUewtUGG7Obq13Jyu9hn8X5XAfZ4AzORnH2Dv9PWlY=";
  };
  # Chinese (Simplified)
  vscode-language-pack-zh-hans = buildVscodeLanguagePack {
    language = "zh-hans";
    hash = "sha256-UdZtbz09XCQkJyzT9vQjRI9koRs1xARhhxqYDtd9dT4=";
  };
  # Chinese (Traditional)
  vscode-language-pack-zh-hant = buildVscodeLanguagePack {
    language = "zh-hant";
    hash = "sha256-3v8AncoF/8w/7KpwLP+Eu0bTng2OjTHkFIA7n9/UHy4=";
  };
  # Japanese
  vscode-language-pack-ja = buildVscodeLanguagePack {
    language = "ja";
    hash = "sha256-XtLIcKuPJCo0URs7eyT9G6bXYBfr0LhPLI8XVj9rhuY=";
  };
  # Korean
  vscode-language-pack-ko = buildVscodeLanguagePack {
    language = "ko";
    hash = "sha256-3jYO42i58PIe4g3Q8vIXbIQy2T4xNRWmflBYAh1txYk=";
  };
  # Czech
  vscode-language-pack-cs = buildVscodeLanguagePack {
    language = "cs";
    hash = "sha256-whGSeNHPqcCowAAyvh3zYhyf5Yhvk6O1ZAYbnPlvUQM=";
  };
  # Portuguese (Brazil)
  vscode-language-pack-pt-br = buildVscodeLanguagePack {
    language = "pt-BR";
    hash = "sha256-EpgOEmul+Klna9sI8il2Fv8Q7aCzLP2JeKXE2EFEniY=";
  };
  # Turkish
  vscode-language-pack-tr = buildVscodeLanguagePack {
    language = "tr";
    hash = "sha256-nsGc+ua6EVXde0DamAAcFQwFgQIa/vLV/F+rEaIHbVw=";
  };
  # Polish
  vscode-language-pack-pl = buildVscodeLanguagePack {
    language = "pl";
    hash = "sha256-7ztfgNAWXwiOTfEa0nuqoKTnSpZRqYxcZb4xGw8fdFE=";
  };
  # Pseudo Language
  vscode-language-pack-qps-ploc = buildVscodeLanguagePack {
    language = "qps-ploc";
    hash = "sha256-/o2CxH2VwlGupRqxbhYInGgBWAGgNMjyLuIqMsgYIZA=";
  };
}
