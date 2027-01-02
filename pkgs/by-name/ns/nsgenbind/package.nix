{
  lib,
  stdenv,
  fetchurl,
  bison,
  flex,
  netsurf-buildsystem,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "nsgenbind";
  version = "0.10";

  src = fetchurl {
    url = "https://download.netsurf-browser.org/libs/releases/nsgenbind-${finalAttrs.version}-src.tar.gz";
    hash = "sha256-uXQlGq+KbopGdjCErM/sCaby2nA70ylvZuMSAZND2dw=";
  };

  nativeBuildInputs = [
    bison
    flex
  ];

  buildInputs = [ netsurf-buildsystem ];

  makeFlags = [
    "PREFIX=$(out)"
    "NSSHARED=${netsurf-buildsystem}/share/netsurf-buildsystem"
  ];

  meta = {
    homepage = "https://www.netsurf-browser.org/";
    description = "Generator for JavaScript bindings for netsurf browser";
    mainProgram = "nsgenbind";
    license = lib.licenses.mit;
    inherit (netsurf-buildsystem.meta) maintainers platforms;
  };
})
