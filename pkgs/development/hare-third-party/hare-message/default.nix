{
  lib,
  stdenv,
  hareHook,
  fetchFromSourcehut,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "hare-message";
  version = "0.26.3.0";

  src = fetchFromSourcehut {
    owner = "~sircmpwn";
    repo = finalAttrs.pname;
    tag = finalAttrs.version;
    hash = "sha256-ec5UM/klBmn4b/Kq9g0/bzyxiYEDucI3jSNS/e63WZ4=";
  };

  nativeBuildInputs = [ hareHook ];

  makeFlags = [ "PREFIX=${placeholder "out"}" ];

  doCheck = true;

  meta = {
    homepage = "https://git.sr.ht/~sircmpwn/hare-message/";
    description = "Internet message format implementation for Hare";
    license = lib.licenses.mpl20;
    maintainers = with lib.maintainers; [ zaphyra ];
    inherit (hareHook.meta) platforms badPlatforms;
  };
})
