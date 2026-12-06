{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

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
  python-iso639,
  python-magic,
  python-oxmsg,
  rapidfuzz,
  regex,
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
  # pi-heif,
  pikepdf,
  pypandoc,
  pypdf,
  python-docx,
  python-pptx,
  sentencepiece,
  tiktoken,
  torch,
  transformers,
  unstructured-inference,
  # unstructured-pytesseract,
  xlrd,
}:

buildPythonPackage (finalAttrs: {
  pname = "unstructured";
  version = "0.27.39";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "Unstructured-IO";
    repo = "unstructured";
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
    python-iso639
    python-magic
    python-oxmsg
    rapidfuzz
    regex
    requests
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
      # pi-heif
      pikepdf
      pypdf
      unstructured-inference
      # unstructured-pytesseract
    ];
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
      openpyxl
      pandas
      xlrd
    ];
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
      sentencepiece
      torch
      transformers
    ];
    local-inference = self.all-docs;
    # paddleocr: unstructured-paddleocr is not packaged
  });

  pythonImportsCheck = [
    "unstructured"
    "unstructured.nlp.tokenize"
    "unstructured.partition.auto"
  ];

  # The test suite needs network access, example documents and many unpackaged
  # dependencies (unstructured-pytesseract, langdetect-rs, pip-licenses, ...).
  doCheck = false;

  meta = {
    description = "Open source libraries and APIs to build custom preprocessing pipelines for labeling, training, or production machine learning pipelines";
    mainProgram = "unstructured";
    homepage = "https://github.com/Unstructured-IO/unstructured";
    changelog = "https://github.com/Unstructured-IO/unstructured/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ happysalada ];
  };
})
