{
  lib,
  fetchFromGitHub,
  unstableGitUpdater,
  buildLua,
  mpv-unwrapped,
}:

buildLua {
  pname = "mpv-thumbfast";
  version = "0-unstable-2026-12-13";

  src = fetchFromGitHub {
    owner = "po5";
    repo = "thumbfast";
    rev = "330d25ff55c749046051370a2afe5cd045e8f9fe";
    hash = "sha256-2rJvszyXGBhjBvTxKY+bxjgM54dmvkNLzQTRBxEDfD0=";
  };
  passthru.updateScript = unstableGitUpdater { };

  passthru.extraWrapperArgs = [
    "--prefix"
    "PATH"
    ":"
    (lib.makeBinPath [ mpv-unwrapped ])
  ];

  meta = {
    description = "High-performance on-the-fly thumbnailer for mpv";
    homepage = "https://github.com/po5/thumbfast";
    license = lib.licenses.mpl20;
    maintainers = with lib.maintainers; [ apfelkuchen6 ];
  };
}
