{
  lib,
  mkKdeDerivation,
  fetchurl,
}:
mkKdeDerivation rec {
  pname = "qrtfreader";
  version = "1.0.0";

  src = fetchurl {
    url = "mirror://kde/stable/qrtfreader/qrtfreader-${version}.tar.xz";
    hash = "sha256-J05vvogsnuju/6wVgbG0rqfNJsJ7JB7sC+pSJm/pbyU=";
  };

  meta.license = with lib.licenses; [
    bsd2
    cc-by-sa-40
    cc0
    lgpl21Plus
  ];
}
