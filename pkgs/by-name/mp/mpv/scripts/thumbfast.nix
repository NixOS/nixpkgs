{
  lib,
  fetchFromGitHub,
  unstableGitUpdater,
  buildLua,
  mpv-unwrapped,
}:

buildLua {
  pname = "mpv-thumbfast";
  version = "0-unstable-2026-11-25";

  src = fetchFromGitHub {
    owner = "po5";
    repo = "thumbfast";
    rev = "3b02f84d6f1fd2fd94110357e06b989883420a8c";
    hash = "sha256-XhN9m4flrGQnnWAjPagiWFPc09KkR8ZIk/kehzXLjuU=";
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
