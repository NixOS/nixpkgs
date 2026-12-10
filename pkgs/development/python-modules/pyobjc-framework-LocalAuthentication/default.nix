{
  buildPythonPackage,
  darwin,
  lib,
  pyobjc-core,
  pyobjc-framework-Security,
  setuptools,
  unittestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "pyobjc-framework-localauthentication";
  pyproject = true;

  inherit (pyobjc-core) version src;

  sourceRoot = "${finalAttrs.src.name}/pyobjc-framework-LocalAuthentication";

  build-system = [
    setuptools
    darwin.DarwinTools # sw_vers
  ];

  buildInputs = [ darwin.libffi ];

  nativeCheckInputs = [
    unittestCheckHook
  ];

  patches = [ ../pyobjc-core/use-PATH-for-macOS-tools.patch ];

  dependencies = [
    pyobjc-core
    pyobjc-framework-Security
  ];

  env.NIX_CFLAGS_COMPILE = toString [
    "-I${darwin.libffi.dev}/include"
    "-Wno-error=unused-command-line-argument"
  ];

  pythonImportsCheck = [
    "LocalAuthentication"
  ];

  meta = {
    description = "PyObjC wrappers for the LocalAuthentication framework on macOS";
    homepage = "https://github.com/ronaldoussoren/pyobjc/tree/main/pyobjc-framework-LocalAuthentication";
    changelog = "https://github.com/ronaldoussoren/pyobjc/releases/tag/${pyobjc-core.src.tag}";
    license = lib.licenses.mit;
    platforms = lib.platforms.darwin;
    maintainers = with lib.maintainers; [ delafthi ];
  };
})
