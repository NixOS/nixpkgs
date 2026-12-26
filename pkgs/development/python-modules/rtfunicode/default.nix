{
  buildPythonPackage,
  lib,
  fetchFromGitHub,
  unittestCheckHook,
  uv-build,
}:

buildPythonPackage (finalAttrs: {
  pname = "rtfunicode";
  version = "2.3";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "mjpieters";
    repo = "rtfunicode";
    tag = "v${finalAttrs.version}";
    hash = "sha256-dmPpMplCQIJMHhNFzOIjKwEHVio2mjFEbDmq1Y9UJkA=";
  };

  pythonRelaxBuildSystem = [ "uv_build" ];

  build-system = [ uv-build ];

  nativeBuildInputs = [ unittestCheckHook ];

  pythonImportsCheck = [ "rtfunicode" ];

  meta = {
    description = "Encoder for unicode to RTF 1.5 command sequences";
    maintainers = [ ];
    license = lib.licenses.bsd2;
    homepage = "https://github.com/mjpieters/rtfunicode";
    changelog = "https://github.com/mjpieters/rtfunicode/releases/tag/${finalAttrs.src.tag}";
  };
})
