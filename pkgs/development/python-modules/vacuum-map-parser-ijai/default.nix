{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  poetry-core,
  pillow,
  protobuf,
  pycryptodome,
  pyprojectVersionPatchHook,
  vacuum-map-parser-base,
}:

buildPythonPackage (finalAttrs: {
  pname = "vacuum-map-parser-ijai";
  version = "0.1.2";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "maksp86";
    repo = "Python-package-vacuum-map-parser-ijai";
    tag = "v${finalAttrs.version}";
    hash = "sha256-RUC1RFQqqFD3K4njepnZ//8ULwxz/eOT/2h3SAIvoYo=";
  };

  build-system = [ poetry-core ];

  nativeBuildInputs = [ pyprojectVersionPatchHook ];

  dependencies = [
    pillow
    # not declared upstream, imported by the generated RobotMap_pb2
    protobuf
    pycryptodome
    vacuum-map-parser-base
  ];

  # No tests
  doCheck = false;

  pythonImportsCheck = [
    "vacuum_map_parser_ijai"
    "vacuum_map_parser_ijai.map_data_parser"
  ];

  meta = {
    description = "Functionalities for Ijai vacuum map parsing";
    homepage = "https://github.com/maksp86/Python-package-vacuum-map-parser-ijai";
    changelog = "https://github.com/maksp86/Python-package-vacuum-map-parser-ijai/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ charludo ];
  };
})
