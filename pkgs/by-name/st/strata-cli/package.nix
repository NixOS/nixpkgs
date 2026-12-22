{
  lib,
  python3Packages,
  fetchFromGitHub,
  makeWrapper,
  nix-update-script,
  versionCheckHook,
  writableTmpDirAsHomeHook,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "strata-cli";
  version = "0.2.31";
  pyproject = false;

  src = fetchFromGitHub {
    owner = "Niko1221";
    repo = "Strata";
    tag = "v${finalAttrs.version}";
    hash = "sha256-9XWH0Hj7WRucXzm3M3JuyCMvqMCgtbUNTCkvkLPzrWY=";
  };

  dependencies = with python3Packages; [
    jinja2
    numpy
    pillow
    psutil
    pyyaml
    regex
    requests
    textual
    tqdm
    truststore
    zstandard
  ];

  nativeBuildInputs = [ makeWrapper ];

  dontConfigure = true;
  dontBuild = true;
  dontWrapPythonPrograms = true;

  installPhase = ''
    runHook preInstall

    app="$out/${python3Packages.python.sitePackages}"
    mkdir -p "$app"/{bench/prompts,docs,metal,third_party}

    cp -r terminal/{strata.py,setup.py,strata_cli,strata_control,serve,data,ref,tools} "$app/"
    install -Dm644 -t "$app" terminal/requirements.txt terminal/requirements-monitor.txt
    cp -r terminal/bench/prompts/standard-v1 "$app/bench/prompts/"
    cp docs/{MANAGEMENT_PROTOCOL.md,TERMINAL_LAUNCH.md} "$app/docs/"
    cp -r engine/metal/tools "$app/metal/"
    cp -r engine/third_party/strata-gguf-py "$app/third_party/"
    install -Dm644 LICENSE "$out/share/doc/strata-cli/LICENSE"

    sed -n 's/^project(strata VERSION \([0-9.]*\).*/\1/p' engine/CMakeLists.txt > "$app/VERSION"
    test -s "$app/VERSION"

    makeWrapper ${
      python3Packages.python.withPackages (_: finalAttrs.passthru.dependencies)
    }/bin/python3 "$out/bin/strata" \
      --add-flags "$app/strata.py" \
      --set PYTHONNOUSERSITE 1 \
      --set STRATA_NO_HANDOVER 1

    runHook postInstall
  '';

  nativeCheckInputs = [
    python3Packages.pytest-xdist
    python3Packages.pytestCheckHook
    versionCheckHook
    writableTmpDirAsHomeHook
  ];

  enabledTestPaths = [
    "terminal/tests/terminal/test_runtime.py"
    "terminal/tests/terminal/test_tuiqa_version.py"
  ];

  pythonImportsCheck = [
    "strata_cli"
    "strata_cli.cli"
    "strata_cli.launch.app"
    "strata_control"
    "serve.server"
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Terminal client for running local AI models with Strata";
    homepage = "https://github.com/Niko1221/Strata";
    changelog = "https://github.com/Niko1221/Strata/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ liberodark ];
    mainProgram = "strata";
    platforms = lib.platforms.linux;
  };
})
