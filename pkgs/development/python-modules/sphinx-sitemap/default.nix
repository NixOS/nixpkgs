{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
  sphinx,
  sphinx-last-updated-by-git,
  sphinx-pytest,
  defusedxml,
  pytestCheckHook,
}:
buildPythonPackage (finalAttrs: {
  pname = "sphinx-sitemap";
  version = "2.9.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "jdillard";
    repo = "sphinx-sitemap";
    tag = "v${finalAttrs.version}";
    hash = "sha256-TiR6F9wMWOGYexSKDzbSPPq0oiIDrZwSiO3a9DajL+0=";
  };

  patches = [
    # Remove once https://github.com/jdillard/sphinx-sitemap/pull/127 with new release is available
    # not using fetchpatch as it is an unmerged pr
    ./fix-sphinx-sitemap.patch
  ];

  build-system = [ setuptools ];

  dependencies = [
    sphinx
    sphinx-last-updated-by-git
  ];

  nativeCheckInputs = [
    pytestCheckHook
    sphinx-pytest
    defusedxml
  ];

  meta = {
    changelog = "https://github.com/jdillard/sphinx-sitemap/releases/tag/${finalAttrs.src.tag}";
    description = "Sitemap generator for Sphinx";
    homepage = "https://github.com/jdillard/sphinx-sitemap";
    maintainers = with lib.maintainers; [ alejandrosame ];
    license = lib.licenses.mit;
  };
})
