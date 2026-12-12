{
  buildPythonPackage,
  cacert,
  fetchFromGitHub,
  lib,
  loguru,
  pyreqwest,
  pytest-asyncio,
  pytest-cov-stub,
  pytestCheckHook,
  respx,
  typer,
  uv-build,
  xmltodict,
}:

buildPythonPackage (finalAttrs: {
  pname = "prowlpy";
  version = "2.0.3";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "OMEGARAZER";
    repo = "prowlpy";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ZJpit2lQxP/bA+XvsK4Chj2H8Fi6NK899iHbvt2r3vk=";
  };

  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail 'uv_build>=0.13.0,<0.14.0' uv_build
  '';

  build-system = [ uv-build ];

  dependencies = [
    pyreqwest
    xmltodict
  ];

  optional-dependencies = {
    cli = [
      loguru
      typer
    ];
  };

  pythonImportsCheck = [ "prowlpy" ];

  nativeCheckInputs = [
    cacert
    pytest-asyncio
    pytest-cov-stub
    pytestCheckHook
    respx
  ]
  ++ lib.concatAttrValues finalAttrs.passthru.optional-dependencies;

  # tests fail without this
  pytestFlags = [ "-v" ];

  meta = {
    changelog = "https://github.com/OMEGARAZER/prowlpy/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    description = "Send push notifications to iPhones using the Prowl API";
    homepage = "https://github.com/OMEGARAZER/prowlpy";
    license = lib.licenses.gpl3Only;
    mainProgram = "prowlpy";
    maintainers = [ lib.maintainers.dotlambda ];
  };
})
