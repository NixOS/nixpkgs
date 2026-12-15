{
  lib,
  fetchFromGitHub,
  python3Packages,
  versionCheckHook,
}:
python3Packages.buildPythonApplication (finalAttrs: {
  pname = "cgt-calc";
  version = "4.1.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "cgt-calc";
    repo = "capital-gains-calculator";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Np7MirDbrUzfgIva+IP7WMyXrqfhU6gQWTrhYhA+xvo=";
  };

  build-system = with python3Packages; [
    hatch-vcs
    hatchling
    setuptools-scm
  ];

  dependencies = with python3Packages; [
    colorama
    defusedxml
    openpyxl
    pandas
    pdfplumber
    pyrate-limiter
    requests
    shtab
    typst
    xlrd
    yfinance
  ];

  pythonRelaxDeps = [
    "pandas"
    "shtab"
  ];

  nativeInstallCheckInputs = [ versionCheckHook ];

  meta = {
    description = "Calculate UK capital gains tax from broker exports for your HMRC Self Assessment";
    homepage = "https://cgt-calc.uk";
    changelog = "https://github.com/cgt-calc/capital-gains-calculator/releases/tag/${finalAttrs.src.tag}";
    license = with lib.licenses; [
      # The code
      mit
      # Bundled Noto Sans fonts
      ofl
      # HMRC reporting fund dates and 2015-2016 exchange rates;
      # the 2002-2014 rates are OGL v2.0, which lib.licenses lacks
      ogluk30
    ];
    mainProgram = "cgt-calc";
    maintainers = with lib.maintainers; [ ambroisie ];
    platforms = lib.platforms.unix;
  };
})
