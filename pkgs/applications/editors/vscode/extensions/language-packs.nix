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
      version ? "1.148.2026120321",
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
    hash = "sha256-jCiGBkzCKJGWlsveruRUSkl7mcY5gGeWUn0GqfcOhnQ=";
  };
  # Italian
  vscode-language-pack-it = buildVscodeLanguagePack {
    language = "it";
    hash = "sha256-91Be83I3WSfzVt601zb+cd0p55rhdo9X0LM/+dKAp8o=";
  };
  # German
  vscode-language-pack-de = buildVscodeLanguagePack {
    language = "de";
    hash = "sha256-gN5IpsYp+ARltaJXzOP3rgnA2lo9Gc3gKeVep7UoZ7I=";
  };
  # Spanish
  vscode-language-pack-es = buildVscodeLanguagePack {
    language = "es";
    hash = "sha256-8caJtRCfkn/UWO1fwDNfOanQCHRisqiIcVsV8EAKlN8=";
  };
  # Russian
  vscode-language-pack-ru = buildVscodeLanguagePack {
    language = "ru";
    hash = "sha256-9T2gNJgFyD1QRj8EbwDZPad31mOKgSWeNsHHp5VMM3M=";
  };
  # Chinese (Simplified)
  vscode-language-pack-zh-hans = buildVscodeLanguagePack {
    language = "zh-hans";
    hash = "sha256-hLIvl8eNLmgqLcEIVSAikEZ1TZsRnwMct+itOC6JD3A=";
  };
  # Chinese (Traditional)
  vscode-language-pack-zh-hant = buildVscodeLanguagePack {
    language = "zh-hant";
    hash = "sha256-06mVie38GqGDe9+bJG1f4QAjLs7qfNAiG0Z0UaPIoSE=";
  };
  # Japanese
  vscode-language-pack-ja = buildVscodeLanguagePack {
    language = "ja";
    hash = "sha256-UCURWTtpqtCyLZcws9YmTW6Z5OX7rqOfzGJvlt2m5YI=";
  };
  # Korean
  vscode-language-pack-ko = buildVscodeLanguagePack {
    language = "ko";
    hash = "sha256-sqOULAvZ5G9t2WcnYPM3HSrmZTVnudEmKP6b2XqDeC0=";
  };
  # Czech
  vscode-language-pack-cs = buildVscodeLanguagePack {
    language = "cs";
    hash = "sha256-fDpI8pySc2zHagTD1nFu98yyyqD/i2vQSnuj18+GKXs=";
  };
  # Portuguese (Brazil)
  vscode-language-pack-pt-br = buildVscodeLanguagePack {
    language = "pt-BR";
    hash = "sha256-3lm6QdNtXTirSCxxMoUeVeENc9N2GChreOexWHNDIbE=";
  };
  # Turkish
  vscode-language-pack-tr = buildVscodeLanguagePack {
    language = "tr";
    hash = "sha256-XiiXWc0JsDXqwjXRbTRL7w0HJWNLcU2Mfw7eNebd9TQ=";
  };
  # Polish
  vscode-language-pack-pl = buildVscodeLanguagePack {
    language = "pl";
    hash = "sha256-/Bx3n8Cex+2THVaP1OJdgclQ+Wep+7X1548jy1IXqX8=";
  };
  # Pseudo Language
  vscode-language-pack-qps-ploc = buildVscodeLanguagePack {
    language = "qps-ploc";
    hash = "sha256-mtBfA0BWV1PcRQ20vX1pl2rghFhBnR4gNVz6eRsZEk0=";
  };
}
