{
  lib,
  fetchPypi,
  python3Packages,
  extraPackages ? ps: [ ],
  nixosTests,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "limnoria";
  version = "2026.12.19";
  pyproject = true;

  src = fetchPypi {
    inherit (finalAttrs) pname version;
    hash = "sha256-6YYi4XgN+fcRKfjly2HKSPkBieUE0Pggq7h8YzpoQbs=";
  };

  postPatch = ''
    substituteInPlace setup.py \
      --replace-fail "version=version" 'version="${finalAttrs.version}"'
  '';

  build-system = [ python3Packages.setuptools ];

  dependencies = with python3Packages; [
    chardet
    cryptography
    feedparser
    mock
    pysocks
    python-dateutil
    python-gnupg
  ];

  nativeCheckInputs = [ python3Packages.pytestCheckHook ];

  checkPhase = ''
    runHook preCheck
    export PATH="$PATH:$out/bin";
    supybot-test test -v --no-network
    runHook postCheck
  '';

  pythonImportsCheck = [
    # full backwards compat with supybot, its predecessor
    "supybot"
  ];

  passthru = {
    PYTHONPATH = python3Packages.makePythonPath (
      finalAttrs.passthru.dependencies ++ (extraPackages python3Packages)
    );
    tests = {
      inherit (nixosTests) limnoria;
    };
  };

  meta = {
    description = "Multipurpose Python IRC bot, designed for flexibility and robustness.";
    homepage = "https://github.com/ProgVal/Limnoria";
    license = lib.licenses.bsd3;
    maintainers = [ lib.maintainers.hexa ];
    mainProgram = "limnoria";
  };
})
