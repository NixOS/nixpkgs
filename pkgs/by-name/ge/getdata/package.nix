{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  libtool,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "getdata";
  version = "0.12.1";
  src = fetchFromGitHub {
    owner = "ketiltrout";
    repo = "getdata";
    tag = "v${finalAttrs.version}";
    hash = "sha256-q2IgpRaGcY7HbIsKQrH649BdcYZN3tsCjWhOXleBniA=";
  };

  nativeBuildInputs = [ autoreconfHook ];
  buildInputs = [ libtool ];

  meta = {
    description = "Reference implementation of the Dirfile Standards";
    license = lib.licenses.lgpl21Plus;
    platforms = lib.platforms.all;
    maintainers = [ lib.maintainers.vbgl ];
    homepage = "https://getdata.sourceforge.net/";
  };
})
