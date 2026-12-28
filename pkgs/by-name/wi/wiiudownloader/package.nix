{
  curl,
  lib,
  makeWrapper,
  stdenvNoCC,
  symlinkJoin,
  wiiudownloader-unwrapped,
}:
let
  titlesPath =
    if stdenvNoCC.hostPlatform.isDarwin then
      ''"$HOME/Library/Application Support/WiiUDownloader/titles.json"''
    else
      ''"''${XDG_CONFIG_HOME:-$HOME/.config}/WiiUDownloader/titles.json"'';
in
symlinkJoin {
  pname = "wiiudownloader";
  inherit (wiiudownloader-unwrapped) version;

  __structuredAttrs = true;
  strictDeps = true;

  nativeBuildInputs = [
    # makeBinaryWrapper doesn't have --run
    makeWrapper
  ];

  paths = [ wiiudownloader-unwrapped ];

  postBuild = ''
    wrapProgram $out/bin/WiiUDownloader --run '[ -e ${titlesPath} ] ||
      ${lib.getExe curl} -4 --compressed -fsSL -H "User-Agent: NUSspliBuilder/2.2" \
        "https://napi.v10lator.de/db?t=go" | '"$out"'/bin/.WiiUDownloader-wrapped_ --import-db - ||
      echo "WiiUDownloader: could not fetch the title database" >&2'
  '';

  passthru = {
    unwrapped = wiiudownloader-unwrapped;
  };

  inherit (wiiudownloader-unwrapped) meta;
}
