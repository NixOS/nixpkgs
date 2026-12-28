{
  lib,
  fetchFromGitHub,
  mkYaziPlugin,
}:
mkYaziPlugin {
  pname = "kanagawa.yazi";
  version = "0-unstable-2026-12-06";

  src = fetchFromGitHub {
    owner = "dangooddd";
    repo = "kanagawa.yazi";
    rev = "cd5d4374f04e77a49587784b2c779a641ed585f9";
    hash = "sha256-nUVAKX2YoBa+gCuMG6uNGA+Pfwq0PJHoQcj9P/xz24I=";
  };

  meta = {
    description = "Kanagawa theme for Yazi";
    homepage = "https://github.com/dangooddd/kanagawa.yazi";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.es-sai-fi ];
  };
}
