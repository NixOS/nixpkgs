{
  lib,
  fetchFromGitHub,
  curl,
  flac,
  lame,
  mp3val,
  python3Packages,
  sox_ng,
}:
let
  runtimeDeps = [
    curl
    flac
    lame
    mp3val
    sox_ng
  ];
in
python3Packages.buildPythonApplication (finalAttrs: {
  pname = "salmon";
  version = "0.26.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "smokin-salmon";
    repo = "smoked-salmon";
    tag = finalAttrs.version;
    hash = "sha256-gSxPoRHGjqwgJV/LGom4LmnBItla9Jamx5HnYYv5lUE=";
  };

  # Upstream tends to use very narrow version constraints
  pythonRelaxDeps = true;

  # `build-system` requirements are seemingly not covered by pythonRelaxDeps
  postPatch = ''
    sed -i 's/requires = \["uv_build.*"\]/requires = ["uv_build"]/' pyproject.toml
  '';

  build-system = with python3Packages; [ uv-build ];

  dependencies =
    with python3Packages;
    [
      aiohttp
      aiohttp-jinja2
      aiohttp-socks
      anyio
      asyncclick
      av
      beautifulsoup4
      curl-cffi
      deluge-client
      humanfriendly
      jinja2
      msgspec
      mutagen
      numpy
      openai
      packaging
      pillow
      platformdirs
      pycambia
      pyimgbox
      pyperclip
      qbittorrent-api
      requests
      send2trash
      tenacity
      tomlkit
      torf
      tqdm
      transmission-rpc
      unidecode
    ]
    ++ beautifulsoup4.optional-dependencies.lxml
    ++ msgspec.optional-dependencies.toml;

  makeWrapperArgs = [
    "--suffix"
    "PATH"
    ":"
    (lib.makeBinPath finalAttrs.passthru.runtimeDeps)
  ];

  passthru = {
    inherit runtimeDeps;
  };

  meta = {
    description = "Toolkit for checking, editing and uploading music. Catered to Gazelle-based trackers";
    homepage = "https://github.com/smokin-salmon/smoked-salmon";
    license = lib.licenses.asl20;
    mainProgram = "salmon";
    maintainers = with lib.maintainers; [
      ambroisie
      undefined-landmark
    ];
  };
})
