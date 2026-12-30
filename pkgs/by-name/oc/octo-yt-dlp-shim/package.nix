{
  deno,
  fetchFromGitHub,
  ffmpeg,
  lib,
  makeWrapper,
  nix-update-script,
  python3Packages,
  yt-dlp,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "octo-yt-dlp-shim";
  version = "2026.12.18";

  src = fetchFromGitHub {
    owner = "winters27";
    repo = "octo";
    tag = finalAttrs.version;
    hash = "sha256-r/xTrcGMU4+nlgmbzDD/H6enjjdNCc14DC3ekTWXys8=";
  };

  sourceRoot = "${finalAttrs.src.name}/yt-dlp-shim";
  pyproject = false;

  propagatedBuildInputs = with python3Packages; [
    flask
    gunicorn
    requests
    ytmusicapi
  ];

  nativeBuildInputs = [ makeWrapper ];
  dontWrapPythonPrograms = true;
  doCheck = false;

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/libexec/octo-yt-dlp-shim"
    install -m644 *.py "$out/libexec/octo-yt-dlp-shim/"

    makeWrapper "${python3Packages.gunicorn}/bin/gunicorn" "$out/bin/octo-yt-dlp-shim" \
      --prefix PYTHONPATH : "$out/libexec/octo-yt-dlp-shim" \
      --add-flags "-w 1 --threads 128 --timeout 120" \
      --prefix PATH : "${
        lib.makeBinPath [
          deno
          ffmpeg
          yt-dlp
        ]
      }"

    runHook postInstall
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "YouTube streaming and download sidecar for Octo";
    homepage = "https://github.com/winters27/octo";
    license = lib.licenses.gpl3Only;
    mainProgram = "octo-yt-dlp-shim";
    platforms = lib.platforms.linux;
  };
})
