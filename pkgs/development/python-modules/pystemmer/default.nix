{
  lib,
  python,
  fetchFromGitHub,
  buildPythonPackage,
  cython,
  setuptools,
  libstemmer,
}:

buildPythonPackage (finalAttrs: {
  pname = "pystemmer";
  version = "3.2.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "snowballstem";
    repo = "pystemmer";
    tag = "v${finalAttrs.version}";
    hash = "sha256-N32cOiuzS2NEBkeuW7gLLVUclgL5EExPVEBW0DAtEDQ=";
  };

  build-system = [
    cython
    setuptools
  ];

  postConfigure = ''
    export PYSTEMMER_SYSTEM_LIBSTEMMER="${lib.getDev libstemmer}/include"
  '';

  env = {
    NIX_CFLAGS_COMPILE = toString [ "-I${lib.getDev libstemmer}/include" ];
    NIX_CFLAGS_LINK = toString [ "-L${libstemmer}/lib" ];
  };

  pythonImportsCheck = [ "Stemmer" ];

  checkPhase = ''
    runHook preCheck
    ${python.interpreter} runtests.py
    runHook postCheck
  '';

  meta = {
    description = "Snowball stemming algorithms, for information retrieval";
    homepage = "https://github.com/snowballstem/pystemmer";
    license = with lib.licenses; [
      bsd3
      mit
    ];
    platforms = lib.platforms.unix;
  };
})
