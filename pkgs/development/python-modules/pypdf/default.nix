{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  flit-core,

  # docs
  sphinxHook,
  sphinx-rtd-theme,
  myst-parser,

  # optionals
  arabic-reshaper,
  brotli,
  cryptography,
  fonttools,
  pillow,
  python-bidi,

  # tests
  fpdf2,
  pytestCheckHook,
  pytest-timeout,
}:
buildPythonPackage (finalAttrs: {
  pname = "pypdf";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "7.3.1";
=======
<<<<<<< HEAD
  version = "7.3.1";
=======
  version = "7.4.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "7.4.0";
=======
  version = "7.3.1";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = true;

  src = fetchFromGitHub {
    owner = "py-pdf";
    repo = "pypdf";
    tag = finalAttrs.version;
    # fetch sample files used in tests
    fetchSubmodules = true;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-vOxOAF+U5I0xUosaOom9nQxO4qqjVLy4uyzRH9trh08=";
=======
<<<<<<< HEAD
    hash = "sha256-vOxOAF+U5I0xUosaOom9nQxO4qqjVLy4uyzRH9trh08=";
=======
    hash = "sha256-Ps+dbIDkloQbt84XnCN77AvBz0G8164stRE8lociELE=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-Ps+dbIDkloQbt84XnCN77AvBz0G8164stRE8lociELE=";
=======
    hash = "sha256-vOxOAF+U5I0xUosaOom9nQxO4qqjVLy4uyzRH9trh08=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  outputs = [
    "out"
    "doc"
  ];

  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail "--disable-socket" ""
  '';

  build-system = [ flit-core ];

  nativeBuildInputs = [
    sphinxHook
    sphinx-rtd-theme
    myst-parser
  ];

  optional-dependencies =
    let
      deps = finalAttrs.passthru.optional-dependencies;
    in
    {
      full = deps.crypto ++ deps.fonts ++ deps.image ++ deps.rtl_text ++ deps.brotli;
      brotli = [ brotli ];
      crypto = [ cryptography ];
      fonts = [ fonttools ];
      image = [ pillow ];
      rtl_text = [
        arabic-reshaper
        python-bidi
      ];
    };

  pythonImportsCheck = [ "pypdf" ];

  nativeCheckInputs = [
    (fpdf2.overridePythonAttrs { doCheck = false; }) # avoid reference loop
    pytestCheckHook
    pytest-timeout
  ]
  ++ finalAttrs.passthru.optional-dependencies.full;

  disabledTestMarks = [
    # don't access the network
    "enable_socket"
  ];

  disabledTests = [
    # timing sensitive, these allocate hundreds of megabytes and assert on a
    # five second pytest-timeout, which slower builders cannot meet
    "test_dictionary_object__read_from_stream__missing_length__limit"
    "test_flatedecode__decode_png_prediction__speed"
  ];

  meta = {
    description = "Pure-python PDF library capable of splitting, merging, cropping, and transforming the pages of PDF files";
    homepage = "https://github.com/py-pdf/pypdf";
    changelog = "https://github.com/py-pdf/pypdf/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ javaes ];
  };
})
