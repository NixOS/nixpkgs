{
  lib,
  buildLua,
  fetchFromGitHub,
  nix-update-script,
  writeShellScript,
  biliass,
}:

buildLua {
  pname = "bdanmaku";
  version = "0-unstable-2026-12-29";

  scriptPath = "bdanmaku.lua";
  src = fetchFromGitHub {
    owner = "UlyssesZh";
    repo = "bdanmaku";
    rev = "4a70e5e65840932d5e58a6bba9c9b754f82af538";
    hash = "sha256-SFwPTwfcr0+a16l0E4QyWEZz7/h0vJg2I0J+8xF4oWk=";
  };

  passthru.extraWrapperArgs = [
    "--prefix"
    "PATH"
    ":"
    (lib.makeBinPath [ biliass ])
  ];

  passthru.updateScript = nix-update-script {
    extraArgs = [ "--version=branch=master" ];
  };

  meta = {
    description = "Mpv plugin to correctly display Bilibili danmaku, powered by biliass";
    homepage = "https://github.com/UlyssesZh/bdanmaku";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ ulysseszhan ];
  };
}
