{
  lib,

  buildPythonPackage,
  notmuch,
  python,
}:

buildPythonPackage {
  inherit (notmuch) pname version src;

  sourceRoot = notmuch.pythonSourceRoot;

  format = "setuptools";

  buildInputs = [
    python
    notmuch
  ];

  postPatch = ''
    substituteInPlace notmuch/version.py \
      --replace-fail "__VERSION__ = '0.38.3'" "__VERSION__ = '${notmuch.version}'"

    sed -i -e '/CDLL/s@"libnotmuch\.@"${notmuch}/lib/libnotmuch.@' \
      notmuch/globals.py
  '';

  # no tests
  doCheck = false;
  pythonImportsCheck = [ "notmuch" ];

  meta = {
    description = "Python wrapper around notmuch";
    homepage = "https://notmuchmail.org/";
    license = lib.licenses.gpl3;
    maintainers = [ ];
  };
}
