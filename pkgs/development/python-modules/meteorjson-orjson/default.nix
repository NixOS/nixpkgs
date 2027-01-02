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

  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail 'uv_build>=0.13.13,<0.14' uv_build
  '';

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
