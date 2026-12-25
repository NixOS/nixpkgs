{
  stdenv,
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
  fetchpatch2,
  beautifulsoup4,
  bitmath,
  bpylist2,
  click,
  mako,
  markdown2,
  more-itertools,
  objexplore,
  packaging,
  pathvalidate,
  pip,
  ptpython,
  psutil,
  pytimeparse2,
  pyyaml,
  requests,
  rich-theme-manager,
  rich,
  shortuuid,
  strpdatetime,
  tenacity,
  textx,
  toml,
  tzdata,
  utitools,
  whenever,
  wrapt,
  wurlitzer,
  xdg-base-dirs,
  # tests
  python,
  pytestCheckHook,
  pytest-mock,
  pytest-xdist,
  writableTmpDirAsHomeHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "osxphotos";
  version = "0.78.3";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "RhetTbull";
    repo = "osxphotos";
    tag = "v${finalAttrs.version}";
    hash = "sha256-nqNM5Y1+PTFybs2aouLW8UnI9BWbbZU0kD2Whfel7ng=";
  };

  patches = [
    # https://github.com/RhetTbull/osxphotos/issues/2339
    (fetchpatch2 {
      name = "CVE-2026-151931.patch";
      url = "https://github.com/RhetTbull/osxphotos/commit/a26af51168f7fb4c9eba50aeff7673182556536f.patch?full_index=1";
      hash = "sha256-dW14Xd1ASzxsO7r+W3nwMEfRRbKW4Y0dfTA1zK+GobA=";
    })
  ];

  pythonRelaxDeps = [
    "bitmath"
    "mako"
    "more-itertools"
    "objexplore"
    "rich"
    "textx"
    "tenacity"
    "whenever"
  ];

  build-system = [ setuptools ];

  dependencies = [
    beautifulsoup4
    bitmath
    bpylist2
    click
    mako
    markdown2
    more-itertools
    objexplore
    packaging
    pathvalidate
    pip
    psutil
    ptpython
    pytimeparse2
    pyyaml
    requests
    rich
    rich-theme-manager
    shortuuid
    strpdatetime
    tenacity
    textx
    toml
    tzdata
    utitools
    whenever
    wrapt
    wurlitzer
    xdg-base-dirs
  ];

  pythonImportsCheck = [ "osxphotos" ];

  env.TZDIR = "${tzdata}/${python.sitePackages}/tzdata/zoneinfo";

  nativeCheckInputs = [
    pytestCheckHook
    pytest-mock
    pytest-xdist
    writableTmpDirAsHomeHook
  ];

  disabledTests = [
    # require network access
    "test_function_url"
    "test_query_function_url"
  ];

  meta = {
    description = "Export photos from Apple's macOS Photos app and query the Photos library database to access metadata about images";
    homepage = "https://github.com/RhetTbull/osxphotos";
    changelog = "https://github.com/RhetTbull/osxphotos/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ sigmanificient ];
    # missing utitools dependency
    broken = true && stdenv.hostPlatform.isDarwin;
  };
})
