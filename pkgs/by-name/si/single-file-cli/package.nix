{
  lib,
  stdenv,
  buildNpmPackage,
  fetchFromGitHub,
  chromium,
  python3,
  nix-update-script,
}:

buildNpmPackage (finalAttrs: {
  pname = "single-file-cli";
  version = "2.35.0";

  src = fetchFromGitHub {
    owner = "gildas-lormeau";
    repo = "single-file-cli";
    tag = "v${finalAttrs.version}";
    hash = "sha256-459VA/Rfgp9vb4STf8k0zfwkqDf/nWjOspFqLEoTEMc=";
  };
  npmDepsHash = "sha256-OuLfZW0xHGkuKOIK4Z08v5UmAmLFZpCm2TrUiLXLCsw=";

  dontNpmBuild = true;

  nativeCheckInputs = [
    chromium
    python3
  ];
  doCheck = stdenv.hostPlatform.isLinux;

  checkPhase = ''
    runHook preCheck

    python -m http.server --bind 127.0.0.1 &
    pid=$!
    trap 'kill "$pid"; wait "$pid" || true' EXIT

    node single-file-node.js \
      --browser-headless \
      --browser-executable-path "$(command -v chromium-browser)" \
      http://127.0.0.1:8000 output.html

    grep -F 'Page saved with SingleFile' output.html
    grep -F 'Directory listing for' output.html

    kill "$pid"
    wait "$pid" || true
    trap - EXIT

    runHook postCheck
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "CLI tool for saving a faithful copy of a complete web page in a single HTML file";
    homepage = "https://github.com/gildas-lormeau/single-file-cli";
    changelog = "https://github.com/gildas-lormeau/single-file-cli/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.agpl3Plus;
    maintainers = with lib.maintainers; [ n8henrie ];
    mainProgram = "single-file";
  };
})
