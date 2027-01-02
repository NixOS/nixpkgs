{
  lib,
  fetchFromGitHub,
  python3Packages,
  makeWrapper,
  nix-update-script,
}:
let
  deps = with python3Packages; [
    bcrypt
    flask
    pyjwt
    requests
    waitress
  ];

  pythonPath = python3Packages.makePythonPath deps;
in
# Upstream ships an application only (poetry `package-mode = false`), not an
# importable Python package; package it as a Python application.
python3Packages.buildPythonApplication (finalAttrs: {
  pname = "neutarr";
  version = "1.12.0";
  format = "other";

  src = fetchFromGitHub {
    owner = "I-am-PUID-0";
    repo = "NeutArr";
    tag = finalAttrs.version;
    hash = "sha256-3H8KgJW0JHVwgSKqj42ebu6q2xyornMAjHWHS/mdfsE=";
  };

  dontConfigure = true;
  dontBuild = true;
  # Upstream sets `package-mode = false`, so no dist-info metadata is built.
  dontCheckPythonMetadata = true;

  dependencies = deps;

  nativeBuildInputs = [ makeWrapper ];

  # NixOS keeps tzdata under /etc/zoneinfo instead of /usr/share/zoneinfo.
  # Upstream checks the latter before applying TZ, so without this fallback it
  # would force UTC on NixOS.
  postPatch = ''
    substituteInPlace src/primary/settings_manager.py \
      --replace-fail \
        'zoneinfo_path = f"/usr/share/zoneinfo/{requested_timezone}"' \
        'zoneinfo_path = f"/usr/share/zoneinfo/{requested_timezone}"
        if not os.path.exists(zoneinfo_path) and os.path.exists(f"/etc/zoneinfo/{requested_timezone}"):
            zoneinfo_path = f"/etc/zoneinfo/{requested_timezone}"'
  '';

  doCheck = true;
  checkPhase = ''
    runHook preCheck
    PYTHONPATH="${pythonPath}" "${python3Packages.python.interpreter}" -m unittest discover -s tests
    runHook postCheck
  '';

  installPhase = ''
    runHook preInstall

    appDir="$out/lib/neutarr"
    mkdir -p "$appDir" "$out/bin"
    cp -r main.py pyproject.toml LICENSE README.md CHANGELOG.md src frontend "$appDir"/

    makeWrapper "${python3Packages.python.interpreter}" "$out/bin/neutarr" \
      --add-flags "$appDir/main.py" \
      --prefix PYTHONPATH : "$out/${python3Packages.python.sitePackages}:$appDir:${pythonPath}" \
      --set-default NEUTARR_VERSION "${finalAttrs.version}" \
      --set-default PYTHONDONTWRITEBYTECODE 1 \
      --set-default PYTHONUNBUFFERED 1

    runHook postInstall
  '';

  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck
    test -x "$out/bin/neutarr"
    test -f "$out/lib/neutarr/frontend/static/css/style.css"
    test -f "$out/lib/neutarr/frontend/templates/index.html"
    test -f "$out/lib/neutarr/src/primary/default_configs/sonarr.json"
    runHook postInstallCheck
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Automated missing media hunter and quality upgrader for *arr apps";
    homepage = "https://github.com/I-am-PUID-0/NeutArr";
    changelog = "https://github.com/I-am-PUID-0/NeutArr/releases/tag/${finalAttrs.version}";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ nimakalantar ];
    platforms = lib.platforms.unix;
    mainProgram = "neutarr";
  };
})
