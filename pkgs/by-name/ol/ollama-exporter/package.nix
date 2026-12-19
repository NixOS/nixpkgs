{
  lib,
  fetchFromGitHub,
  nixosTests,
  python3Packages,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "ollama-exporter";
  version = "0.1.0";
  pyproject = false;

  src = fetchFromGitHub {
    owner = "frcooper";
    repo = "ollama-exporter";
    tag = "v${finalAttrs.version}";
    hash = "sha256-2zgNeXbaNr/aOva++F3kFgRfmxvsu12Zy8SLEGGnBi0=";
  };

  postPatch = ''
    sed -i '1i #!/usr/bin/env python3' ollama_exporter.py
  '';

  dependencies = with python3Packages; [
    anyio
    fastapi
    httpx
    prometheus-client
    uvicorn
  ];

  installPhase = ''
    runHook preInstall

    install -Dm755 ollama_exporter.py $out/bin/ollama-exporter

    runHook postInstall
  '';

  nativeCheckInputs = with python3Packages; [ pytestCheckHook ];

  passthru.tests = {
    inherit (nixosTests.prometheus-exporters) ollama;
  };

  __darwinAllowLocalNetworking = true;

  meta = {
    description = "Prometheus exporter and HTTP proxy for Ollama";
    homepage = "https://github.com/frcooper/ollama-exporter";
    changelog = "https://github.com/frcooper/ollama-exporter/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.unlicense;
    maintainers = with lib.maintainers; [ rhoriguchi ];
    mainProgram = "ollama-exporter";
  };
})
