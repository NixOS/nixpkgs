{
  lib,
  fetchFromGitHub,
  mkYaziPlugin,
  jdupes,
  bash,
}:
mkYaziPlugin {
  pname = "dupes.yazi";
  version = "0.2.2";

  src = fetchFromGitHub {
    owner = "mshnwq";
    repo = "dupes.yazi";
    tag = "v0.2.2";
    hash = "sha256-0XJUQ3O68vQIWauRctlnbhM3YEbY1fyih6WYDCk8rjw=";
  };

  postPatch = ''
    substituteInPlace main.lua --replace-fail \
      'set_state("cmdline", "jdupes")' \
      'set_state("cmdline", "${lib.getExe jdupes}")'
    substituteInPlace main.lua --replace-fail \
      'set_state("shell", "bash")' \
      'set_state("shell", "${lib.getExe bash}")'
  '';

  meta = {
    description = "Duplicate files plugin for Yazi";
    homepage = "https://github.com/Mshnwq/dupes.yazi";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ mshnwq ];
  };
}
