{
  lib,
  buildDunePackage,
  fetchFromGitHub,
  ctypes,
  integers,
}:

buildDunePackage (finalAttrs: {
  pname = "posix-base";
  version = "4.1.0";

  src = fetchFromGitHub {
    owner = "savonet";
    repo = "ocaml-posix";
    tag = "v${finalAttrs.version}";
    hash = "sha256-07j7qTTxhWQQ7UxNmvG4ugtu+U3UQChAE/yM1sGqyAw=";
  };

  propagatedBuildInputs = [
    ctypes
    integers
  ];

  meta = {
    homepage = "https://www.liquidsoap.info/ocaml-posix/";
    description = "Base module for the posix bindings";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.vbgl ];
  };
})
