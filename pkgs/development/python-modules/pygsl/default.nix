{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  fetchpatch2,
  fetchurl,
  pkg-config,
  gsl,
  swig,
  meson-python,
  numpy,
  pytestCheckHook,
}:
let
  gsl_2_8 = gsl.overrideAttrs (
    prevAttrs: finalAttrs: {
      version = "2.8";
      src = fetchurl {
        inherit (finalAttrs.src) url;
        hash = "sha256-apnu7RVjLGNUiVsd1ULtWoVcDxXZrRMmxv4rLJ5CMZA=";
      };

      patches = [
        (fetchpatch2 {
          url = "https://github.com/macports/macports-ports/raw/90be777d2ce451d3c23783cb2be0efab9732e4d0/math/gsl/files/patch-fix-linking.diff";
          extraPrefix = "";
          hash = "sha256-lweYndIxcM5+4ckIUubkD9XbJbqkfdK+y9c3aRzmq0M=";
        })
      ];
    }
  );
in
buildPythonPackage rec {
  pname = "pygsl";
  version = "2.6.7";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "pygsl";
    repo = "pygsl";
    tag = "v${version}";
    hash = "sha256-rr34Xvnwq5OvZUa2BqkpUgj8w1GGgKUMxVHDioJ7G0o=";
  };

  nativeBuildInputs = [
    pkg-config
    swig
  ];
  buildInputs = [
    gsl_2_8
  ];

  build-system = [
    meson-python
    numpy
  ];
  dependencies = [
    numpy
  ];

  preCheck = ''
    cd tests
  '';
  nativeCheckInputs = [ pytestCheckHook ];

  meta = {
    description = "Python interface for GNU Scientific Library";
    homepage = "https://github.com/pygsl/pygsl";
    changelog = "https://github.com/pygsl/pygsl/blob/${src.tag}/ChangeLog";
    license = lib.licenses.gpl2Plus;
    maintainers = with lib.maintainers; [ matthiasbeyer ];
  };
}
