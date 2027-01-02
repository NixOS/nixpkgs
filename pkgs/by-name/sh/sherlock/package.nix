{
  lib,
  fetchFromGitHub,
  python3,
}:

python3.pkgs.buildPythonApplication (finalAttrs: {
  pname = "sherlock-project";
  version = "0.16.2";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "sherlock-project";
    repo = "sherlock";
    tag = "v${finalAttrs.version}";
    hash = "sha256-pc8/04+W77rvMnK0zYaYkHvmZ5N8gYFM6ZNRHN4o1MM=";
  };

  patches = [
    # Avoid hardcoding sherlock
    ./fix-sherlock-bin-test.patch
  ];

  postPatch = ''
    substituteInPlace tests/sherlock_interactives.py \
      --replace-fail @sherlockBin@ "$out/bin/sherlock"
    substituteInPlace sherlock_project/__init__.py \
      --replace-fail "__version__     = get_version()" "__version__ = \"${finalAttrs.version}\""
  '';

  dependencies = with python3.pkgs; [
    certifi
    colorama
    openpyxl
    pandas
    pysocks
    requests
    requests-futures
    stem
    torrequest
    tomli
  ];

  build-system = with python3.pkgs; [
    poetry-core
  ];

  pythonRelaxDeps = [
    "pandas"
  ];

  nativeCheckInputs = with python3.pkgs; [
    rstr
    pytestCheckHook
    jsonschema
  ];

  disabledTestMarks = [
    # tests require internet access
    "online"
  ];

  meta = {
    homepage = "https://sherlockproject.xyz/";
    description = "Hunt down social media accounts by username across social networks";
    license = lib.licenses.mit;
    mainProgram = "sherlock";
    maintainers = with lib.maintainers; [ applePrincess ];
  };
})
