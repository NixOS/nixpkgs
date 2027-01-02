{
  lib,
  python3Packages,
  fetchPypi,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "vimwiki-markdown";
  version = "0.4.1";
  pyproject = true;

  src = fetchPypi {
    inherit (finalAttrs) version pname;
    hash = "sha256-hJl0OTE6kHucVGOxgOZBG0noYRfxma3yZSrUWEssLN4=";
  };

  build-system = with python3Packages; [ setuptools ];

  dependencies = with python3Packages; [
    markdown
    pygments
  ];

  pythonImportsCheck = [ "vimwiki_markdown" ];

  doCheck = false; # no tests

  meta = {
    description = "Vimwiki markdown plugin";
    homepage = "https://github.com/WnP/vimwiki_markdown";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ seqizz ];
    mainProgram = "vimwiki_markdown";
  };
})
