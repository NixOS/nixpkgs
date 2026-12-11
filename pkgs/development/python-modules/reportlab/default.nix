{
  lib,
  buildPythonPackage,
  charset-normalizer,
  fetchPypi,
  freetype,
  pillow,
  setuptools,
  python,
  isPyPy,
}:

let
  ft = freetype.overrideAttrs (oldArgs: {
    dontDisableStatic = true;
  });
in
buildPythonPackage rec {
  pname = "reportlab";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "5.1.0";
=======
<<<<<<< HEAD
  version = "5.1.0";
=======
  version = "5.1.3";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "5.1.3";
=======
  version = "5.1.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = true;

  # See https://bitbucket.org/pypy/compatibility/wiki/reportlab%20toolkit
  disabled = isPyPy;

  src = fetchPypi {
    inherit pname version;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-aHggBGRSfodnLRnp98/Gu4kOOmkx50rGoajRdUqlVnE=";
=======
<<<<<<< HEAD
    hash = "sha256-aHggBGRSfodnLRnp98/Gu4kOOmkx50rGoajRdUqlVnE=";
=======
    hash = "sha256-jmotD7SEEHLyFKFH3MTqY56OJ2806XQvvRAoSVvXqmo=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-jmotD7SEEHLyFKFH3MTqY56OJ2806XQvvRAoSVvXqmo=";
=======
    hash = "sha256-aHggBGRSfodnLRnp98/Gu4kOOmkx50rGoajRdUqlVnE=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  postPatch = ''
    # Remove all the test files that require access to the internet to pass.
    rm tests/test_lib_utils.py
    rm tests/test_platypus_general.py
    rm tests/test_platypus_images.py

    # Remove the tests that require Vera fonts installed
    rm tests/test_graphics_render.py
    rm tests/test_graphics_charts.py
  '';

  build-system = [ setuptools ];

  buildInputs = [ ft ];

  dependencies = [
    charset-normalizer
    pillow
  ];

  checkPhase = ''
    runHook preCheck
    pushd tests
    ${python.interpreter} runAll.py
    popd
    runHook postCheck
  '';

  meta = {
    changelog = "https://hg.reportlab.com/hg-public/reportlab/file/tip/CHANGES.md";
    description = "Open Source Python library for generating PDFs and graphics";
    homepage = "https://www.reportlab.com/";
    license = lib.licenses.bsd3;
    maintainers = [ ];
  };
}
