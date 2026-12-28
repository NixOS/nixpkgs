{
  lib,
  buildPythonPackage,
  defusedxml,
  fetchFromGitHub,
  filetype,
  flit-core,
  opencv4,
  pillow-heif,
  pillow,
  pytestCheckHook,
  wand,
}:

buildPythonPackage rec {
  pname = "willow";
  version = "1.12.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "wagtail";
    repo = "Willow";
    tag = "v${version}";
    hash = "sha256-vboQwOEDRdbwmLT2EW1iF98ZuyzEzlrP2k2ZcvVKjFE=";
  };

  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail 'flit_core >=3.2,<4' flit_core
  '';

  build-system = [ flit-core ];

  dependencies = [
    filetype
    defusedxml
  ];

  optional-dependencies = {
    wand = [ wand ];
    pillow = [ pillow ];
    heif = [ pillow-heif ];
  };

  nativeCheckInputs = [
    opencv4
    pytestCheckHook
  ]
  ++ lib.concatAttrValues optional-dependencies;

  disabledTests = [
    # Flaky: wand.exceptions.MissingDelegateError: no decode delegate for this image format
    "test_gif"
  ];

  meta = {
    description = "Python image library that sits on top of Pillow, Wand and OpenCV";
    homepage = "https://github.com/torchbox/Willow/";
    changelog = "https://github.com/wagtail/Willow/releases/tag/v${version}";
    license = lib.licenses.bsd2;
    maintainers = with lib.maintainers; [
      kuflierl
    ];
  };
}
