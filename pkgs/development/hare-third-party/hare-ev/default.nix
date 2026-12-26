{
  fetchFromSourcehut,
  hareHook,
  lib,
  stdenv,
  gitUpdater,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "hare-ev";
  version = "0.26.3.0";

  src = fetchFromSourcehut {
    owner = "~sircmpwn";
    repo = "hare-ev";
    tag = finalAttrs.version;
    hash = "sha256-WJ3d9qasdoV4/Oo5S4UNielE5xu7dW8PRNeqbPE8mLw=";
  };

  nativeCheckInputs = [ hareHook ];

  makeFlags = [ "PREFIX=${placeholder "out"}" ];

  doCheck = true;

  passthru.updateScript = gitUpdater { };

  meta = {
    description = "Event loop for Hare programs";
    homepage = "https://sr.ht/~sircmpwn/hare-ev";
    license = lib.licenses.mpl20;
    maintainers = with lib.maintainers; [ colinsane ];
    inherit (hareHook.meta) platforms badPlatforms;
  };
})
