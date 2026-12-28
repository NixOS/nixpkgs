{
  lib,
  fetchFromGitHub,
  unstableGitUpdater,
  buildLua,
}:

buildLua {
  pname = "mpv-skipsilence";
  version = "0-unstable-2026-12-23";

  src = fetchFromGitHub {
    owner = "ferreum";
    repo = "mpv-skipsilence";
    rev = "c1f5af55bb5528dc5d65b7945bf9d383d61e2592";
    hash = "sha256-zosb/DNvSTb3EHPIbkhO3cxu+AoThMKSImAS8+AZ52E=";
  };

  passthru.updateScript = unstableGitUpdater { };

  meta = {
    description = "Increase playback speed during silence";
    homepage = "https://github.com/ferreum/mpv-skipsilence";
    license = lib.licenses.gpl2Only;
    maintainers = with lib.maintainers; [ mksafavi ];
  };
}
