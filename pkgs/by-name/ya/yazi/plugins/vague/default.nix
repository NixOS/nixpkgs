{
  lib,
  fetchFromGitHub,
  mkYaziPlugin,
}:
mkYaziPlugin {
  pname = "vague.yazi";
  version = "0-unstable-2026-07-23";

  src = fetchFromGitHub {
    owner = "vague-theme";
    repo = "vague.yazi";
    rev = "b44fd1d80938e9bae3f7d9314bee27f075ffa260";
    hash = "sha256-+OtyTDX9z0+IhrLa7gMVdP6yb/aOHgmKombMMzfori4=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  meta = {
    description = "Vague theme for Yazi";
    homepage = "https://github.com/vague-theme/vague.yazi";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.vimlinuz ];
  };
}
