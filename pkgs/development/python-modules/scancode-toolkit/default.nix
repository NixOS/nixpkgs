{
  lib,
  attrs,
  beautifulsoup4,
  bitarray,
  boolean-py,
  buildPythonPackage,
  chardet,
  click,
  colorama,
  commoncode,
  container-inspector,
  cyseq,
  debian-inspector,
  dparse2,
  extractcode,
  extractcode-7z,
  extractcode-libarchive,
  fasteners,
  fetchPypi,
  fingerprints,
  flot,
  ftfy,
  gemfileparser2,
  html5lib,
  importlib-metadata,
  intbitset,
  jaraco-functools,
  javaproperties,
  jinja2,
  jsonstreams,
  license-expression,
  licensedcode-index,
  lxml,
  markupsafe,
  multiregex,
  normality,
  packageurl-python,
  packvers,
  parameter-expansion-patched,
  pefile,
  pip-requirements-parser,
  pkginfo2,
  pluggy,
  plugincode,
  publicsuffix2,
  pyahocorasick,
  pycryptodome,
  pygmars,
  pygments,
  pymaven-patch,
  pytestCheckHook,
  python,
  requests,
  saneyaml,
  spdx-tools,
  text-unidecode,
  tomli,
  typecode,
  typecode-libmagic,
  urlpy,
  writableTmpDirAsHomeHook,
  xmltodict,
}:

buildPythonPackage (finalAttrs: {
  pname = "scancode-toolkit";
  version = "33.0.0";
  pyproject = true;

  src = fetchPypi {
    pname = "scancode_toolkit";
    inherit (finalAttrs) version;
    hash = "sha256-+DIfM0fpezPqHjlWtgdCvpOsjZkThZx6WPDq7oAPGAA=";
  };

  patches = [ ./0001-remove-add_hookspecs-call-incompatible-with-pluggy-1.4.patch ];

  postPatch = ''
    cp pyproject-scancode-toolkit.toml pyproject.toml
  '';

  dontConfigure = true;

  build-system = [ flot ];

  pythonRelaxDeps = [
    "fingerprints"
    "normality"
    "pluggy"
    "spdx-tools"
  ];

  dependencies = [
    attrs
    beautifulsoup4
    bitarray
    boolean-py
    chardet
    click
    colorama
    commoncode
    container-inspector
    cyseq
    debian-inspector
    dparse2
    extractcode
    extractcode-7z
    extractcode-libarchive
    fasteners
    fingerprints
    ftfy
    gemfileparser2
    html5lib
    importlib-metadata
    intbitset
    jaraco-functools
    javaproperties
    jinja2
    jsonstreams
    license-expression
    licensedcode-index
    lxml
    markupsafe
    multiregex
    normality
    packageurl-python
    packvers
    parameter-expansion-patched
    pefile
    pip-requirements-parser
    pkginfo2
    pluggy
    plugincode
    publicsuffix2
    pyahocorasick
    pycryptodome
    pygmars
    pygments
    pymaven-patch
    requests
    saneyaml
    spdx-tools
    text-unidecode
    tomli
    typecode
    typecode-libmagic
    urlpy
    xmltodict
  ];

  nativeBuildInputs = [ writableTmpDirAsHomeHook ];

  nativeCheckInputs = [ pytestCheckHook ];

  preCheck = ''
    export SCANCODE_LICENSE_INDEX_CACHE="${licensedcode-index}/${python.sitePackages}/licensedcode/data/cache"
  '';

  # Link the pre-built license index into scancode's own package tree so
  # scancode_config finds it instead of trying to mkdir in the read-only store.
  postInstall = ''
    ln -s ${licensedcode-index}/${python.sitePackages}/licensedcode/data \
      $out/${python.sitePackages}/licensedcode/data
  '';

  pythonImportsCheck = [ "scancode" ];

  # Takes a long time and doesn't appear to do anything
  dontStrip = true;

  meta = {
    description = "Tool to scan code for license, copyright, package and their documented dependencies and other interesting facts";
    homepage = "https://github.com/aboutcode-org/scancode-toolkit";
    changelog = "https://github.com/aboutcode-org/scancode-toolkit/blob/v${finalAttrs.version}/CHANGELOG.rst";
    license = with lib.licenses; [
      asl20
      cc-by-40
    ];
    maintainers = with lib.maintainers; [ eljamm ];
    teams = with lib.teams; [ ngi ];
  };
})
