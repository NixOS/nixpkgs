{
  lib,
  fetchFromGitHub,
  mkYaziPlugin,
}:
mkYaziPlugin {
  pname = "mount.yazi";
  version = "0-unstable-2026-12-02";

  src = fetchFromGitHub {
    owner = "yazi-rs";
    repo = "plugins";
    rev = "97fc4fe162280bbb9bc0d9d77c3c46a1f2518036";
    hash = "sha256-yOdK1DM7SQEhtF4sjVZUxrsftvcNS5dD23dC90zb5y4=";
  };

  meta = {
    description = "Mount manager for Yazi";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ khaneliman ];
  };
}
