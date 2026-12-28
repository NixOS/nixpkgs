{
  lib,
  rel,
  buildKodiAddon,
  fetchzip,
  addonUpdateScript,
}:
buildKodiAddon rec {
  pname = "inputstreamhelper";
  namespace = "script.module.inputstreamhelper";
  version = "0.8.6";

  src = fetchzip {
    url = "https://mirrors.kodi.tv/addons/${lib.toLower rel}/${namespace}/${namespace}-${version}.zip";
    hash = "sha256-FpJ0TDJpRgZjRexwWSSK7B7q4JO5IOljswbQD4maKvg=";
  };

  passthru = {
    pythonPath = "lib";
    updateScript = addonUpdateScript {
      attrPath = "kodi.packages.inputstreamhelper";
    };
  };

  meta = {
    homepage = "https://github.com/emilsvennesson/script.module.inputstreamhelper";
    description = "Simple Kodi module that makes life easier for add-on developers relying on InputStream based add-ons and DRM playback";
    license = lib.licenses.mit;
    teams = [ lib.teams.kodi ];
  };
}
