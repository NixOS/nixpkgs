{
  buildPythonPackage,
  meteorjson,
  pyprojectVersionPatchHook,
  uv-build,
}:

buildPythonPackage (finalAttrs: {
  pname = "meteorjson-orjson";
  inherit (meteorjson) version src;
  pyproject = true;

  sourceRoot = "${finalAttrs.src.name}/orjson-compat";

  pythonRelaxBuildSystem = [ "uv_build" ];

  nativeBuildInputs = [
    pyprojectVersionPatchHook
  ];

  build-system = [ uv-build ];

  dependencies = [ meteorjson ];

  pythonImportsCheck = [ "_meteorjson_orjson" ];

  meta = {
    description = "Opt-in orjson import compatibility for meteorjson";
    homepage = "https://github.com/trailofbits/meteorjson/tree/main/orjson-compat";
    inherit (meteorjson.meta) changelog license maintainers;
  };
})
