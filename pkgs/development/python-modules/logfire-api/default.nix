{
  buildPythonPackage,
  logfire-sdk,

  # build system
  hatchling,
}:

buildPythonPackage (finalAttrs: {
  pname = "logfire-api";
  inherit (logfire-sdk) version src;
  pyproject = true;

  sourceRoot = "${finalAttrs.src.name}/logfire-api";

  build-system = [ hatchling ];

  pythonImportsCheck = [ "logfire_api" ];

  meta = logfire-sdk.meta // {
    description = "Shim for the Logfire SDK which does nothing unless Logfire is installed";
  };
})
