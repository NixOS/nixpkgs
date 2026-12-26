{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libuninameslist";
  version = "20261216";

  src = fetchFromGitHub {
    owner = "fontforge";
    repo = "libuninameslist";
    rev = finalAttrs.version;
    hash = "sha256-FqVQfMwGkkmJOjABy8k0dGWHMTEjOp+NtIk4u+pKfy4=";
  };

  nativeBuildInputs = [
    autoreconfHook
  ];

  meta = {
    homepage = "https://github.com/fontforge/libuninameslist/";
    changelog = "https://github.com/fontforge/libuninameslist/blob/${finalAttrs.version}/ChangeLog";
    description = "Library of Unicode names and annotation data";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ erictapen ];
    platforms = lib.platforms.all;
  };
})
