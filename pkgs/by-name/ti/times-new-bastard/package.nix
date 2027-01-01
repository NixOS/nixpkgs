{
  lib,
  stdenvNoCC,
  fetchzip,
  installFonts,
}:
let
  version = "1.0";
in
stdenvNoCC.mkDerivation {
  pname = "times-new-bastard";
  inherit version;

  src = fetchzip {
    url = "https://github.com/weiweihuanghuang/Times-New-Bastard/releases/download/v${version}/TimesNewBastardv${version}.zip";
    hash = "sha256-1qY2f6ICz6MBWAMtpFCD4BOOa5+FNp9DoNY/YRU1RCU=";
    stripRoot = false;
  };

  nativeBuildInputs = [ installFonts ];
  dontInstallWebfonts = true;
  strictDeps = true;
  __structuredAttrs = true;

  meta = {
    homepage = "https://github.com/weiweihuanghuang/Times-New-Bastard";
    description = "It's Times New Roman but every seventh letter is jarringly sans serif";
    license = lib.licenses.agpl3Only;
    platforms = lib.platforms.all;
    maintainers = [ lib.maintainers.akari202 ];
  };
}
