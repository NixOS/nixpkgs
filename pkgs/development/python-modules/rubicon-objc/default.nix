{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
  setuptools-scm,
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "rubicon-objc";
  version = "0.6.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "beeware";
    repo = "rubicon-objc";
    tag = "v${finalAttrs.version}";
    hash = "sha256-73OOVBw/7DYIlCGvpCpjfm6KeDOsOTGMGPjqeXrR5bI=";
  };

  postPatch = ''
    sed -i 's/"setuptools==.*"/"setuptools"/' pyproject.toml
    sed -i 's/"setuptools_scm==.*"/"setuptools_scm"/' pyproject.toml
  '';

  build-system = [
    setuptools
    setuptools-scm
  ];

  preCheck = ''
    make darwin
  '';

  nativeCheckInputs = [ pytestCheckHook ];

  disabledTests = [
    # Fatal Python error: Aborted (NSApplication cannot run in the sandbox)
    "test_cocoa_lifecycle"
  ];

  pythonImportsCheck = [ "rubicon.objc" ];

  __darwinAllowLocalNetworking = true;

  meta = {
    description = "Bridge interface between Python and Objective-C";
    homepage = "https://github.com/beeware/rubicon-objc/";
    changelog = "https://github.com/beeware/rubicon-objc/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ natsukium ];
    platforms = lib.platforms.darwin;
  };
})
