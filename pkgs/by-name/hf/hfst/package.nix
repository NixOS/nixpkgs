{
  lib,
  autoreconfHook,
  bison,
  flex,
  foma,
  fetchFromGitHub,
  gettext,
  icu,
  stdenv,
  swig,
  pkg-config,
  zlib,
  openfst,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "hfst";
  version = "3.17.3";

  src = fetchFromGitHub {
    owner = "hfst";
    repo = "hfst";
    tag = "v${finalAttrs.version}";
    hash = "sha256-inDLCRiFTLhZTbxBN4/6WCoDvkqgfhlarhtRy17Zdw4=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    autoreconfHook
    bison
    flex
    pkg-config
    swig
  ];

  buildInputs = [
    foma
    gettext
    icu
    zlib
    openfst
  ];

  configureFlags = [
    "--enable-all-tools"
    "--with-foma-upstream=true"
    # Host icu-config, which is not on PATH; the pkg-config fallback misses libicuuc
    "ICU_CONFIG=${lib.getDev icu}/bin/icu-config"
  ];

  meta = {
    description = "FST language processing library";
    homepage = "https://github.com/hfst/hfst";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ lurkki ];
    platforms = lib.platforms.unix;
  };
})
