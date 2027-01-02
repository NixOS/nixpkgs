{
  fetchFromSourcehut,
  hareHook,
  lib,
  stdenv,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "hare-json";
  version = "0.26.3.0";

  src = fetchFromSourcehut {
    owner = "~sircmpwn";
    repo = "hare-json";
    tag = finalAttrs.version;
    hash = "sha256-A7jV567blSRtljeKhwiwf5Veu/oXn6CmRXUCbrap2Ww=";
  };

  nativeBuildInputs = [ hareHook ];

  makeFlags = [ "PREFIX=${placeholder "out"}" ];

  doCheck = true;

  meta = {
    homepage = "https://git.sr.ht/~sircmpwn/hare-json/";
    description = "This package provides JSON support for Hare";
    license = lib.licenses.mpl20;
    maintainers = with lib.maintainers; [ starzation ];
    inherit (hareHook.meta) platforms badPlatforms;
  };
})
