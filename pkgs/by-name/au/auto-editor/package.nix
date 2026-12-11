{
  lib,
  stdenv,
  buildNimPackage,
  fetchFromGitHub,

  ffmpeg-full,
  yt-dlp,
  lame,
  libopus,
  x264,
  dav1d,
  zlib,
  alsa-lib,
  libass,

  python3,
  python3Packages,
}:

buildNimPackage rec {
  pname = "auto-editor";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "31.11.0";
=======
<<<<<<< HEAD
  version = "31.11.0";
=======
  version = "31.12.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "31.12.0";
=======
  version = "31.11.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "WyattBlue";
    repo = "auto-editor";
    tag = version;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-HNJ7yvM9RjOFwDgmGgzxPXq76KeQXNMUnjvYytF8uhA=";
=======
<<<<<<< HEAD
    hash = "sha256-HNJ7yvM9RjOFwDgmGgzxPXq76KeQXNMUnjvYytF8uhA=";
=======
    hash = "sha256-Su1b6Jb1AWQtE3Rb6neeUdL2Eq7K6kyqxINtqZIp7Rg=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-Su1b6Jb1AWQtE3Rb6neeUdL2Eq7K6kyqxINtqZIp7Rg=";
=======
    hash = "sha256-HNJ7yvM9RjOFwDgmGgzxPXq76KeQXNMUnjvYytF8uhA=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  lockFile = ./lock.json;

  buildInputs = [
    ffmpeg-full
    lame # Upstream uses a minimal, unpackaged fork of `lame` named `bwlame`.
    libopus
    x264
    dav1d
    zlib
    libass
  ]
  ++ lib.optional stdenv.hostPlatform.isLinux alsa-lib;

  env = {
    # Nothing should be dynamically linked, as ffmpeg should already link it.
    DISABLE_HEVC = "1";
    DISABLE_WHISPER = "1";
    DISABLE_VPX = "1";
    DISABLE_SVTAV1 = "1";
    DISABLE_VPL = "1";
    DISABLE_LIBASS = "1"; # configs.nim also links downstream dependencies (for upstream packaging), this disables that
  };

  nimDefines = [
    "libass" # Required to get auto-editor to detect libass
  ];

  nimFlags = [
    "--clib:ass"
  ];

  postPatch = ''
    substituteInPlace src/log.nim \
      --replace-fail '"yt-dlp"' '"${lib.getExe yt-dlp}"'

    # buildNimPackage hack
    substituteInPlace ae.nimble \
      --replace-fail '"main=auto-editor"' '"main"'
  '';

  nativeCheckInputs = [
    python3
    python3Packages.av
  ];

  postInstall = ''
    mv $out/bin/main $out/bin/auto-editor
  '';

  meta = {
    changelog = "https://github.com/WyattBlue/auto-editor/releases/tag/${src.tag}";
    description = "Command line application for automatically editing video and audio by analyzing a variety of methods, most notably audio loudness";
    homepage = "https://auto-editor.com/";
    license = lib.licenses.unlicense;
    mainProgram = "auto-editor";
    maintainers = with lib.maintainers; [
      tomasajt
      utopiatopia
    ];
    platforms = lib.platforms.unix;
  };
}
