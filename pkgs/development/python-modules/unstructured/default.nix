{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  symlinkJoin,

  # build-system
  setuptools,

  # core networking and async dependencies
  anyio,
  backoff,
  certifi,
  httpcore,
  httpx,
  h11,
  nest-asyncio,
  requests,
  requests-toolbelt,
  sniffio,
  urllib3,

  # core parsing and processing
  beautifulsoup4,
  chardet,
  charset-normalizer,
  emoji,
  filetype,
  html5lib,
  idna,
  joblib,
  # jsonpath-python,
  nltk,
  nltk-data,
  olefile,
  orderly-set,
  python-dateutil,
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)

  # build-system
  hatchling,

  # dependencies
  beautifulsoup4,
  certifi,
  charset-normalizer,
  emoji,
  filelock,
  filetype,
  html5lib,
  installer,
  langdetect,
  lxml,
  nh3,
  numba,
  numpy,
  psutil,
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  symlinkJoin,

  # build-system
  setuptools,

  # core networking and async dependencies
  anyio,
  backoff,
  certifi,
  httpcore,
  httpx,
  h11,
  nest-asyncio,
  requests,
  requests-toolbelt,
  sniffio,
  urllib3,

  # core parsing and processing
  beautifulsoup4,
  chardet,
  charset-normalizer,
  emoji,
  filetype,
  html5lib,
  idna,
  joblib,
  # jsonpath-python,
  nltk,
  nltk-data,
  olefile,
  orderly-set,
  python-dateutil,
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  python-iso639,
  python-magic,
  python-oxmsg,
  rapidfuzz,
  regex,
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  soupsieve,
  webencodings,

  # core data handling
  dataclasses-json,
  deepdiff,
  marshmallow,
  mypy-extensions,
  packaging,
  typing-extensions,
  typing-inspect,

  # core system utilities
  cffi,
  cryptography,
  psutil,
  pycparser,
  six,
  tqdm,
  wrapt,

  # document format support
  markdown,
  pdfminer-six,
  pdfplumber,
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
  requests,
  spacy,
  spacy-models,
  tqdm,
  typing-extensions,
  unstructured-client,
  urllib3,
  wrapt,

  # optional-dependencies
  google-cloud-vision,
  markdown,
  msoffcrypto-tool,
  openai-whisper,
  openpyxl,
  pandas,
  pdf2image,
  pdfminer-six,
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  soupsieve,
  webencodings,

  # core data handling
  dataclasses-json,
  deepdiff,
  marshmallow,
  mypy-extensions,
  packaging,
  typing-extensions,
  typing-inspect,

  # core system utilities
  cffi,
  cryptography,
  psutil,
  pycparser,
  six,
  tqdm,
  wrapt,

  # document format support
  markdown,
  pdfminer-six,
  pdfplumber,
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  # pi-heif,
  pikepdf,
  pypandoc,
  pypdf,
  python-docx,
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  unstructured-client,
  # unstructured-pytesseract,
  # optional dependencies
  # csv
  pytz,
  tzdata,
  # markdown
  importlib-metadata,
  zipp,
  # pdf
  opencv-python,
  paddlepaddle,
  pdf2image,
  # unstructured-paddleocr,
  # pptx
  lxml,
  pillow,
  python-pptx,
  xlsxwriter,
  # xslx
  et-xmlfile,
  networkx,
  numpy,
  numba,
  openpyxl,
  pandas,
  xlrd,
  # huggingface
  langdetect,
  sacremoses,
  sentencepiece,
  torch,
  transformers,
  # local-inference
  unstructured-inference,
  # test dependencies
  pytestCheckHook,
  black,
  coverage,
  click,
  freezegun,
  # , label-studio-sdk
  mypy,
  pytest-cov-stub,
  pytest-mock,
  vcrpy,
  grpcio,
}:
let
  version = "0.18.31";

  # unstructured downloads these NLTK corpora at import time unless they are already on
  # nltk.data.path, which fails in offline or read-only builds. Bundle them and register
  # the directory in postPatch. It must be named "nltk_data": unstructured's resolver
  # uses paths ending in "nltk_data" as-is and appends "/nltk_data" to any others.
  nltkData = symlinkJoin {
    name = "nltk_data";
    paths = with nltk-data; [
      averaged-perceptron-tagger-eng
      punkt-tab
    ];
  };
in
buildPythonPackage rec {
  pname = "unstructured";
  inherit version;
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
  python-pptx,
  sentencepiece,
  tiktoken,
  torch,
  transformers,
  unstructured-inference,
  # unstructured-pytesseract,
  xlrd,

  # tests
  freezegun,
  networkx,
  pandoc,
  pydantic,
  pytest-benchmark,
  pytest-mock,
  pytest-xdist,
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "unstructured";
  version = "0.27.39";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  unstructured-client,
  # unstructured-pytesseract,
  # optional dependencies
  # csv
  pytz,
  tzdata,
  # markdown
  importlib-metadata,
  zipp,
  # pdf
  opencv-python,
  paddlepaddle,
  pdf2image,
  # unstructured-paddleocr,
  # pptx
  lxml,
  pillow,
  python-pptx,
  xlsxwriter,
  # xslx
  et-xmlfile,
  networkx,
  numpy,
  numba,
  openpyxl,
  pandas,
  xlrd,
  # huggingface
  langdetect,
  sacremoses,
  sentencepiece,
  torch,
  transformers,
  # local-inference
  unstructured-inference,
  # test dependencies
  pytestCheckHook,
  black,
  coverage,
  click,
  freezegun,
  # , label-studio-sdk
  mypy,
  pytest-cov-stub,
  pytest-mock,
  vcrpy,
  grpcio,
}:
let
  version = "0.18.31";

  # unstructured downloads these NLTK corpora at import time unless they are already on
  # nltk.data.path, which fails in offline or read-only builds. Bundle them and register
  # the directory in postPatch. It must be named "nltk_data": unstructured's resolver
  # uses paths ending in "nltk_data" as-is and appends "/nltk_data" to any others.
  nltkData = symlinkJoin {
    name = "nltk_data";
    paths = with nltk-data; [
      averaged-perceptron-tagger-eng
      punkt-tab
    ];
  };
in
buildPythonPackage rec {
  pname = "unstructured";
  inherit version;
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = true;

  src = fetchFromGitHub {
    owner = "Unstructured-IO";
    repo = "unstructured";
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    tag = version;
    hash = "sha256-2RGwuCVnoKkqYFVzW7nWuaB9B4IguKSfLO7u1qqAALk=";
  };

  build-system = [ setuptools ];

  postPatch = ''
    substituteInPlace unstructured/nlp/tokenize.py \
      --replace-fail 'import nltk' 'import nltk; nltk.data.path.append("${nltkData}")'
  '';

  dependencies = [
    # Base dependencies
    anyio
    backoff
    beautifulsoup4
    certifi
    cffi
    chardet
    charset-normalizer
    click
    cryptography
    dataclasses-json
    deepdiff
    emoji
    filetype
    h11
    html5lib
    httpcore
    httpx
    idna
    joblib
    # jsonpath-python
    langdetect
    lxml
    marshmallow
    mypy-extensions
    nest-asyncio
    nltk
    numba
    numpy
    olefile
    orderly-set
    packaging
    psutil
    pycparser
    pypdf
    python-dateutil
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
    tag = finalAttrs.version;
    hash = "sha256-7mJKaUR64BgOBGJTe4kTfuxHqynY3bGdgouhe1uw8kM=";
  };

  # unstructured downloads the en_core_web_sm spaCy model into site-packages on first use
  # unless it is already installed, which fails in the read-only store. The model is a
  # dependency below, so turn the download off to get a clear error if it ever goes missing.
  postPatch = ''
    substituteInPlace unstructured/partition/utils/config.py \
      --replace-fail '_get_bool("UNSTRUCTURED_SPACY_AUTO_INSTALL", True)' \
                     '_get_bool("UNSTRUCTURED_SPACY_AUTO_INSTALL", False)'
  '';

  build-system = [ hatchling ];

  pythonRelaxDeps = [ "installer" ];

  dependencies = [
    beautifulsoup4
    certifi
    charset-normalizer
    emoji
    filelock
    filetype
    html5lib
    installer
    langdetect
    lxml
    nh3
    numba
    numpy
    psutil
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    tag = version;
    hash = "sha256-2RGwuCVnoKkqYFVzW7nWuaB9B4IguKSfLO7u1qqAALk=";
  };

  build-system = [ setuptools ];

  postPatch = ''
    substituteInPlace unstructured/nlp/tokenize.py \
      --replace-fail 'import nltk' 'import nltk; nltk.data.path.append("${nltkData}")'
  '';

  dependencies = [
    # Base dependencies
    anyio
    backoff
    beautifulsoup4
    certifi
    cffi
    chardet
    charset-normalizer
    click
    cryptography
    dataclasses-json
    deepdiff
    emoji
    filetype
    h11
    html5lib
    httpcore
    httpx
    idna
    joblib
    # jsonpath-python
    langdetect
    lxml
    marshmallow
    mypy-extensions
    nest-asyncio
    nltk
    numba
    numpy
    olefile
    orderly-set
    packaging
    psutil
    pycparser
    pypdf
    python-dateutil
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    python-iso639
    python-magic
    python-oxmsg
    rapidfuzz
    regex
    requests
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    requests-toolbelt
    six
    sniffio
    soupsieve
    tqdm
    typing-extensions
    typing-inspect
    unstructured-client
    urllib3
    webencodings
    wrapt
  ];

  optional-dependencies = rec {
    all-docs = csv ++ docx ++ epub ++ pdf ++ req-markdown ++ odt ++ org ++ pptx ++ xlsx;
    csv = [
      numpy
      pandas
      python-dateutil
      pytz
      tzdata
    ];
    docx = [
      lxml
      python-docx
      typing-extensions
    ];
    epub = [ pypandoc ];
    req-markdown = [
      importlib-metadata
      markdown
      zipp
    ];
    odt = [
      lxml
      pypandoc
      python-docx
      typing-extensions
    ];
    org = [
      pypandoc
    ];
    paddleocr = [
      opencv-python
      # paddlepaddle # 3.12 not supported for now
      pdf2image
      # unstructured-paddleocr
    ];
    pdf = [
      pdf2image
      pdfminer-six
      pdfplumber
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
    spacy
    spacy-models.en_core_web_sm
    tqdm
    typing-extensions
    unstructured-client
    urllib3
    wrapt
  ];

  optional-dependencies = lib.fix (self: {
    csv = [ pandas ];
    doc = self.docx;
    docx = [ python-docx ];
    epub = [ pypandoc ];
    image = [
      google-cloud-vision
      pdf2image
      pdfminer-six
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    requests-toolbelt
    six
    sniffio
    soupsieve
    tqdm
    typing-extensions
    typing-inspect
    unstructured-client
    urllib3
    webencodings
    wrapt
  ];

  optional-dependencies = rec {
    all-docs = csv ++ docx ++ epub ++ pdf ++ req-markdown ++ odt ++ org ++ pptx ++ xlsx;
    csv = [
      numpy
      pandas
      python-dateutil
      pytz
      tzdata
    ];
    docx = [
      lxml
      python-docx
      typing-extensions
    ];
    epub = [ pypandoc ];
    req-markdown = [
      importlib-metadata
      markdown
      zipp
    ];
    odt = [
      lxml
      pypandoc
      python-docx
      typing-extensions
    ];
    org = [
      pypandoc
    ];
    paddleocr = [
      opencv-python
      # paddlepaddle # 3.12 not supported for now
      pdf2image
      # unstructured-paddleocr
    ];
    pdf = [
      pdf2image
      pdfminer-six
      pdfplumber
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
      # pi-heif
      pikepdf
      pypdf
      unstructured-inference
      # unstructured-pytesseract
    ];
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    pptx = [
      lxml
      pillow
      python-pptx
      xlsxwriter
    ];
    xlsx = [
      et-xmlfile
      networkx
      numpy
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
    md = [ markdown ];
    odt = [
      pypandoc
      python-docx
    ];
    org = [ pypandoc ];
    pdf = self.image;
    ppt = self.pptx;
    pptx = [ python-pptx ];
    rtf = [ pypandoc ];
    rst = [ pypandoc ];
    tsv = self.csv;
    xlsx = [
      msoffcrypto-tool
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    pptx = [
      lxml
      pillow
      python-pptx
      xlsxwriter
    ];
    xlsx = [
      et-xmlfile
      networkx
      numpy
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
      openpyxl
      pandas
      xlrd
    ];
<<<<<<< HEAD
<<<<<<< HEAD
    huggingface = [
      langdetect
      sacremoses
=======
<<<<<<< HEAD
<<<<<<< HEAD
    huggingface = [
      langdetect
      sacremoses
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    audio = [ openai-whisper ];
    all-docs = lib.unique (
      self.audio
      ++ self.csv
      ++ self.docx
      ++ self.epub
      ++ self.image
      ++ self.md
      ++ self.odt
      ++ self.org
      ++ self.pptx
      ++ self.rtf
      ++ self.rst
      ++ self.xlsx
    );
    chunking-tokens = [ tiktoken ];
    huggingface = [
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    huggingface = [
      langdetect
      sacremoses
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
      sentencepiece
      torch
      transformers
    ];
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  pythonImportsCheck = [
    "unstructured"
    # exercises the bundled NLTK corpora lookup, so the build catches an attempted download
    "unstructured.nlp.tokenize"
  ];

  # the import-time NLTK download is handled via nltkData above, but the test suite has
  # further offline/data requirements that are not yet verified, so keep it disabled.
  doCheck = false;

  nativeCheckInputs = [
    pytestCheckHook
    black
    coverage
    click
    freezegun
    mypy
    pytest-cov-stub
    pytest-mock
    vcrpy
    grpcio
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
    local-inference = self.all-docs;
    # paddleocr: unstructured-paddleocr is not packaged
  });

  pythonImportsCheck = [
    "unstructured"
    "unstructured.nlp.tokenize"
    "unstructured.partition.auto"
  ];

  nativeCheckInputs = [
    freezegun
    networkx
    pandoc
    pydantic
    pytest-benchmark
    pytest-mock
    pytest-xdist
    pytestCheckHook
  ]
  # chunking-tokens (tiktoken) is left out: it downloads its encodings from the network,
  # and the token-based chunking tests skip without it
  ++ lib.unique (
    finalAttrs.passthru.optional-dependencies.csv
    ++ finalAttrs.passthru.optional-dependencies.docx
    ++ finalAttrs.passthru.optional-dependencies.epub
    ++ finalAttrs.passthru.optional-dependencies.md
    ++ finalAttrs.passthru.optional-dependencies.odt
    ++ finalAttrs.passthru.optional-dependencies.pptx
    ++ finalAttrs.passthru.optional-dependencies.xlsx
  );

  preCheck = ''
    export HOME=$(mktemp -d)
    # upstream's Makefile exports this as "false", which the code reads as set
    export UNSTRUCTURED_INCLUDE_DEBUG_METADATA=1
  '';

  enabledTestPaths = [ "test_unstructured" ];

  disabledTestPaths = [
    # need unstructured-pytesseract or pi-heif, which are not packaged, and a newer
    # unstructured-inference
    "test_unstructured/partition/pdf_image"
    "test_unstructured/partition/test_auto.py"
    "test_unstructured/partition/test_strategies.py"
    "test_unstructured/partition/common/test_common.py"
    "test_unstructured/partition/utils/test_sorting.py"
    "test_unstructured/metrics/test_evaluate.py"
    "test_unstructured/metrics/test_table_alignment.py"
    "test_unstructured/metrics/test_table_detection_metrics.py"
    "test_unstructured/metrics/test_table_structure.py"
    "test_unstructured/metrics/test_text_extraction.py"
    # need langdetect-rs, which is not packaged
    "test_unstructured/partition/common/test_lang.py"
    # need soffice from libreoffice
    "test_unstructured/partition/test_doc.py"
    "test_unstructured/partition/test_ppt.py"
    # need torch, transformers, cv2 or weaviate-client, which are optional and heavy
    "test_unstructured/cleaners/test_translate.py"
    "test_unstructured/staging/test_huggingface.py"
    "test_unstructured/metrics/test_detection_prediction_ownership.py"
    "test_unstructured/metrics/test_detection_threshold_precision.py"
    "test_unstructured/partition/utils/test_xycut.py"
    "test_unstructured/staging/test_weaviate.py"
  ];

  disabledTests = [
    # the runtime spaCy model download is disabled in postPatch
    "test_auto_install_stays_the_default"
    "test_the_install_lock_serializes_separate_process_groups"
    "test_spacy_auto_install"
    # start a bare interpreter without the test environment on its path
    "test_blocked_daemon_transport_does_not_prevent_process_exit"
    "it_import_unstructured_succeeds_when_opted_out"
    "it_import_unstructured_runs_telemetry_once_by_default"
    "it_import_unstructured_uses_a_bounded_gpu_probe"
    "test_fresh_spawn_and_import_silence"
    # the source tree is under $TMPDIR, so its files have no last-modified date
    "test_partition_csv_from_file_path_gets_last_modified_from_filesystem"
    "test_partition_docx_from_file_path_gets_last_modified_from_filesystem"
    "test_partition_html_from_filename_pulls_last_modified_from_filesystem"
    "test_partition_pptx_from_file_path_gets_last_modified_from_filesystem"
    # partitions PDF and image attachments, which needs the OCR stack
    "test_partition_msg_can_process_attachments"
    # tiktoken downloads its encodings from the network
    "it_fills_the_token_budget_when_combining_short_sections"
    # expect json.dumps(indent=...) to hit RecursionError and skip only on Python 3.14+,
    # but Python 3.13 here also uses the C encoder for indented output
    "and_it_raises_ValueError_when_a_valid_payload_is_too_deep_to_pretty_print"
    "and_it_raises_ValueError_when_a_valid_line_is_too_deep_to_pretty_print"
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  };

  pythonImportsCheck = [
    "unstructured"
    # exercises the bundled NLTK corpora lookup, so the build catches an attempted download
    "unstructured.nlp.tokenize"
  ];

  # the import-time NLTK download is handled via nltkData above, but the test suite has
  # further offline/data requirements that are not yet verified, so keep it disabled.
  doCheck = false;

  nativeCheckInputs = [
    pytestCheckHook
    black
    coverage
    click
    freezegun
    mypy
    pytest-cov-stub
    pytest-mock
    vcrpy
    grpcio
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  ];

  meta = {
    description = "Open source libraries and APIs to build custom preprocessing pipelines for labeling, training, or production machine learning pipelines";
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    mainProgram = "unstructured-ingest";
    homepage = "https://github.com/Unstructured-IO/unstructured";
    changelog = "https://github.com/Unstructured-IO/unstructured/blob/${src.tag}/CHANGELOG.md";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ happysalada ];
  };
}
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
    mainProgram = "unstructured";
    homepage = "https://github.com/Unstructured-IO/unstructured";
    changelog = "https://github.com/Unstructured-IO/unstructured/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ happysalada ];
  };
})
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    mainProgram = "unstructured-ingest";
    homepage = "https://github.com/Unstructured-IO/unstructured";
    changelog = "https://github.com/Unstructured-IO/unstructured/blob/${src.tag}/CHANGELOG.md";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ happysalada ];
  };
}
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
