{
  lib,
  aws-lc,
  buildPythonPackage,
  fetchPypi,
  pkg-config,
  rustPlatform,

  # tests
  pytest-asyncio,
  pytestCheckHook,
  python-dotenv,
}:
buildPythonPackage (finalAttrs: {
  pname = "opendal";
  version = "0.47.12";
  pyproject = true;

  src = fetchPypi {
    inherit (finalAttrs) pname version;
    hash = "sha256-VD+lhXhYASu7V8C6hzQgnUo+UxWZypdu4j3GCSDfzZU=";
  };

  cargoRoot = "bindings/python";

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs)
      pname
      version
      src
      cargoRoot
      ;
    hash = "sha256-Lg6drXQLgmVKODmnK2FPaXLCoHtySx3ayfYhl8pEU38=";
  };

  env = {
    PYO3_USE_ABI3_FORWARD_COMPATIBILITY = 1;
  };

  build-system = [
    rustPlatform.cargoSetupHook
    rustPlatform.maturinBuildHook
  ];

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [ aws-lc ];

  pythonImportsCheck = [ "opendal" ];

  preCheck = ''
    cd bindings/python
  '';

  nativeCheckInputs = [
    pytest-asyncio
    pytestCheckHook
    python-dotenv
  ];

  meta = {
    description = "native Python binding for Apache OpenDAL";
    homepage = "https://github.com/apache/opendal/blob/main/bindings/python";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ GaetanLepage ];
  };
})
