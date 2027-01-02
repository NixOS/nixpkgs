{
  lib,
  python3Packages,
  fetchurl,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "mir.qualia";
  version = "2.0.0";
  pyproject = true;

  src = fetchurl {
    url = "mirror://pypi/m/mir.qualia/mir.qualia-${finalAttrs.version}.tar.gz";
    hash = "sha256-qSJGnXMKAcHYQwReFX2q84ktIbktjqsBhwlSVpY0ePk=";
  };

  build-system = with python3Packages; [ setuptools ];

  pythonImportsCheck = [ "mir" ];

  nativeCheckInputs = with python3Packages; [
    pytest-cov-stub
    pytestCheckHook
  ];

  meta = {
    description = "Dynamically enable sections of config files";
    mainProgram = "qualia";
    homepage = "https://github.com/darkfeline/mir.qualia";
    license = lib.licenses.asl20;
    maintainers = [ lib.maintainers.srhb ];
  };
})
