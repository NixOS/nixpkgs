{
  lib,
  fetchFromSourcehut,
  python3Packages,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "brutalmaze";
  version = "1.1.1";
  pyproject = true;

  src = fetchFromSourcehut {
    owner = "~cnx";
    repo = "brutalmaze";
    tag = finalAttrs.version;
    hash = "sha256-nrylnCmGOvVAYdB6oiqRy9TVqEqFe02MvL6iM3AsINQ=";
  };

  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail "pygame" "pygame-ce"
  '';

  nativeBuildInputs = with python3Packages; [
    flit-core_3
  ];

  propagatedBuildInputs = with python3Packages; [
    loca
    palace
    pygame-ce
  ];

  doCheck = false; # there's no test

  meta = {
    description = "Minimalist thrilling shoot 'em up game";
    mainProgram = "brutalmaze";
    homepage = "https://brutalmaze.readthedocs.io";
    license = lib.licenses.agpl3Plus;
    maintainers = [ lib.maintainers.McSinyx ];
  };
})
