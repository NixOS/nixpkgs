{
  buildPythonPackage,
  cattrs,
  fetchFromGitHub,
  lib,
  lxml,
  markdown,
  pathspec,
  pymdown-extensions,
  pytestCheckHook,
  pyyaml,
  requests,
  setuptools,
  truststore,
  versionCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "markdown-to-confluence";
  version = "0.6.7";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "hunyadi";
    repo = "md2conf";
    tag = finalAttrs.version;
    hash = "sha256-XVmy9In/f10ng9Cv18F0HlGkqk7zbq+UP0U+JSKxcZk=";
  };

  build-system = [ setuptools ];

  dependencies = [
    cattrs
    lxml
    markdown
    pathspec
    pymdown-extensions
    pyyaml
    requests
    truststore
  ];

  pythonRelaxDeps = [
    "lxml" # nixpkgs has 6.1.3; upstream requires >=6.2
    "pymdown-extensions" # https://github.com/NixOS/nixpkgs/pull/571450
  ];

  nativeCheckInputs = [
    pytestCheckHook
    versionCheckHook
  ];

  # Integration tests require credentials and a live Confluence instance.
  enabledTestPaths = [ "tests" ];

  pythonImportsCheck = [ "md2conf" ];

  meta = {
    description = "Publish Markdown files to Confluence wiki";
    homepage = "https://github.com/hunyadi/md2conf";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ attila ];
    mainProgram = "md2conf";
    sourceProvenance = [ lib.sourceTypes.fromSource ];
  };
})
