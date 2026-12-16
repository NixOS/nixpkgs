{
  lib,
  stdenv,
  buildPythonPackage,
  fetchFromGitHub,
  nix-update-script,

  # dependencies
  attrs,
  beautifulsoup4,
  defusedxml,
  devpi-common,
  devpi-server,
  docutils,
  pygments,
  pyramid,
  pyramid-chameleon,
  readme-renderer,
  setuptools,
  whoosh,

  # tests
  pytestCheckHook,
  pytest-cov-stub,
  packaging-legacy,
  webtest,
}:

buildPythonPackage (finalAttrs: {
  pname = "devpi-web";
  version = "5.2.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "devpi";
    repo = "devpi";
    tag = "web-${finalAttrs.version}";
    hash = "sha256-QDs3Ue4F5NzkqvB44R9PXctcMh1+2+CNING1l4yG2MU=";
  };

  sourceRoot = "${finalAttrs.src.name}/web";

  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail ', "setuptools_changelog_shortener"' ""
  '';

  build-system = [ setuptools ];

  dependencies = [
    attrs
    beautifulsoup4
    defusedxml
    devpi-common
    devpi-server
    docutils
    pygments
    pyramid
    pyramid-chameleon
    readme-renderer
    whoosh
  ]
  ++ readme-renderer.optional-dependencies.md;

  nativeCheckInputs = [
    pytestCheckHook
    pytest-cov-stub
    packaging-legacy
    webtest
  ];

  disabledTests = [
    # https://github.com/devpi/devpi/issues/1136
    "test_markdown_description_with_content_type"
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    # https://github.com/devpi/devpi/issues/1114
    "test_dont_index_deleted_mirror"
  ];

  pythonImportsCheck = [ "devpi_web" ];

  passthru.skipBulkUpdate = true;

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--version-regex"
      "web-[0-9.]+"
    ];
  };

  meta = {
    homepage = "https://github.com/devpi/devpi";
    description = "Web view for devpi-server";
    changelog = "https://github.com/devpi/devpi/blob/${finalAttrs.src.tag}/common/CHANGELOG";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      confus
    ];
  };
})
