{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  tcl-9_1,

  # build-system
  pybind11,
  pybind11-stubgen,
  setuptools,

  # tests
  pytestCheckHook,
}:

buildPythonPackage (finalAttrs: {
  pname = "minitcl";
  version = "9.1.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "librelane";
    repo = "minitcl-python";
    tag = "v${finalAttrs.version}";
    hash = "sha256-xWGzrN5k3pfUKC8nOaMCwWFU9Iu/bqSVemiB0b6RaLg=";
  };

  # use nixpkgs' Tcl instead of the tcl submodule
  postPatch = ''
    substituteInPlace setup.py \
      --replace-fail \
        '__file_dir__ / "tcl" / "generic" / "tcl.h"' \
        'Path("${lib.getDev tcl-9_1}/include/tcl.h")' \
      --replace-fail \
        'include_dirs=[tcl / "generic"],' \
        'include_dirs=["${lib.getDev tcl-9_1}/include"],' \
      --replace-fail \
        'extra_objects=[str(tcl / "libtcl9.1.a")],' \
        "" \
      --replace-fail \
        'libraries=["z"]' \
        'libraries=["${tcl-9_1.libPrefix}"]' \
      --replace-fail \
        '"build_ext": build_minitcl' \
        '"build_ext": build_ext'
  '';

  build-system = [
    pybind11
    pybind11-stubgen
    setuptools
  ];

  buildInputs = [ tcl-9_1 ];

  nativeCheckInputs = [ pytestCheckHook ];

  # test the installed module, which has the compiled extension
  preCheck = ''
    rm -r minitcl
  '';

  pythonImportsCheck = [ "minitcl" ];

  meta = {
    description = "Minimal Python bindings to the Tcl interpreter";
    homepage = "https://github.com/librelane/minitcl-python";
    changelog = "https://github.com/librelane/minitcl-python/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ gonsolo ];
  };
})
