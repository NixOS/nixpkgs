{
  lib,
  buildPythonPackage,
  fetchPypi,
  callPackage,
  rustPlatform,

  # dependencies
  httpx,
  jsonpatch,
  mcp,
  mistralai,
  pydantic,
  pyyaml,
  structlog,
  tenacity,
}:

buildPythonPackage (finalAttrs: {
  pname = "mistralai-vibe-harness";
  version = "0.1.49";
  pyproject = true;

  # The source lives in a private monorepo, only the sdist is published
  src = fetchPypi {
    pname = "mistralai_vibe_harness";
    inherit (finalAttrs) version;
    hash = "sha256-KyEOjp0iOdSNENaJbXGCLtZO63QZ73kUHFBZNEoIkk0=";
  };

  cargoRoot = "harness/core";
  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs) pname version src;
    sourceRoot = "mistralai_vibe_harness-${finalAttrs.version}/${finalAttrs.cargoRoot}";
    hash = "sha256-4IjDxmUgBApVgNxYFnYmlKGPWcBqYkn60rkzIH+NWi0=";
  };

  nativeBuildInputs = [
    rustPlatform.cargoSetupHook
    rustPlatform.maturinBuildHook
  ];

  env = {
    # The v8 crate would otherwise download these at build time
    RUSTY_V8_ARCHIVE = finalAttrs.passthru.librusty_v8.archive;
    RUSTY_V8_SRC_BINDING_PATH = finalAttrs.passthru.librusty_v8.srcBinding;
  };

  dependencies = [
    httpx
    jsonpatch
    mcp
    mistralai
    pydantic
    pyyaml
    structlog
    tenacity
  ];

  pythonImportsCheck = [
    "mistralai.vibe.harness"
    "mistralai.vibe.harness.core._native"
  ];

  # The sdist does not ship any test
  doCheck = false;

  passthru = {
    librusty_v8 = callPackage ./librusty_v8.nix { };
  };

  meta = {
    description = "Mistral Vibe Harness runtime and bindings";
    homepage = "https://pypi.org/project/mistralai-vibe-harness/";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ GaetanLepage ];
  };
})
