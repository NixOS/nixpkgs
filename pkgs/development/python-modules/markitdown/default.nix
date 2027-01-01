{
  lib,
  stdenv,
  buildPythonPackage,
  fetchFromGitHub,

  # patches
  fetchpatch,

  # build-system
  hatchling,

  # dependencies
  azure-ai-documentintelligence,
  azure-identity,
  beautifulsoup4,
  certifi,
  charset-normalizer,
  defusedxml,
  lxml,
  magika,
  mammoth,
  markdownify,
  olefile,
  openpyxl,
  pandas,
  pdfminer-six,
  pdfplumber,
  pydub,
  python-pptx,
  requests,
  speechrecognition,
  xlrd,
  youtube-transcript-api,

  # tests
  pytestCheckHook,
  pyyaml,

  # passthru
  gitUpdater,
}:

let
  isNotAarch64Linux = !(stdenv.hostPlatform.isLinux && stdenv.hostPlatform.isAarch64);
in
buildPythonPackage (finalAttrs: {
  pname = "markitdown";
  version = "0.1.10";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "microsoft";
    repo = "markitdown";
    tag = "v${finalAttrs.version}";
    hash = "sha256-I+9fj//PIqXYRJhSyu0nmeV4K8N2nQl1idgtUDmFXvY=";
  };

  sourceRoot = "${finalAttrs.src.name}/packages/markitdown";

  # Strip the monorepo path down to this package's source root.
  patchFlags = [ "-p3" ];

  patches = [
    # DOCX XXE hardening and a flaky PDF test fix:
    # https://github.com/microsoft/markitdown/pull/3056
    (fetchpatch {
      name = "defusedxml-xxe-and-flaky-pdf-test.patch";
      url = "https://github.com/microsoft/markitdown/commit/3ad018d01cdd2227f8e0942c18b199df547503b5.patch";
      hash = "sha256-z1a52laHug429Ro/bhGut44JJ4ywK0cu5KLuPgZUc04=";
    })
  ];

  build-system = [ hatchling ];

  optional-dependencies = {
    all = [
      python-pptx
      mammoth
      pandas
      openpyxl
      xlrd
      lxml
      pdfminer-six
      pdfplumber
      olefile
      pydub
      speechrecognition
      youtube-transcript-api
      azure-ai-documentintelligence
      azure-identity
    ];
    pptx = [ python-pptx ];
    docx = [
      mammoth
      lxml
    ];
    xlsx = [
      pandas
      openpyxl
    ];
    xls = [
      pandas
      xlrd
    ];
    pdf = [
      pdfminer-six
      pdfplumber
    ];
    outlook = [ olefile ];
    audio-transcription = [
      pydub
      speechrecognition
    ];
    youtube-transcription = [ youtube-transcript-api ];
    az-doc-intel = [
      azure-ai-documentintelligence
      azure-identity
    ];
  };

  dependencies = [
    beautifulsoup4
    certifi
    requests
    markdownify
    magika
    charset-normalizer
    defusedxml
  ];

  # aarch64-linux fails cpuinfo test, because /sys/devices/system/cpu/ does not exist in the sandbox:
  # terminate called after throwing an instance of 'onnxruntime::OnnxRuntimeException'
  #
  # -> Skip all tests that require importing markitdown
  pythonImportsCheck = lib.optionals isNotAarch64Linux [ "markitdown" ];
  doCheck = isNotAarch64Linux;

  nativeCheckInputs = [
    pytestCheckHook
    pyyaml
  ]
  ++ finalAttrs.passthru.optional-dependencies.all;

  disabledTestPaths = [
    # Requires optional azure-ai-contentunderstanding, unavailable in nixpkgs.
    "tests/test_cu.py"
  ];

  disabledTests = [
    # Require network access (without skipping the mocked HTTPS speech test)
    "test_convert_http_uri"
    "test_convert_url"
    "test_markitdown_remote"
    "test_speech_transcription and not test_speech_transcription_uses_https"

    # Require optional azure-ai-contentunderstanding, unavailable in nixpkgs.
    "test_cu_file_types"
  ];

  passthru.updateScript = gitUpdater {
    # Drop the "v" tag prefix before version comparison.
    rev-prefix = "v";
    # Skip PEP 440 pre-release tags.
    ignoredVersions = "(a|b|rc)[0-9]+$";
  };

  meta = {
    description = "Python tool for converting files and office documents to Markdown";
    homepage = "https://github.com/microsoft/markitdown";
    changelog = "https://github.com/microsoft/markitdown/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ malik ];
  };
})
