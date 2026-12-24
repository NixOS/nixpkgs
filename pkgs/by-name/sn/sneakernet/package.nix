{
  lib,
  fetchFromSourcehut,
  stdenv,
  hareHook,
  hareThirdParty,
  scdoc,
  ...
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "sneakernet";
  version = "0.0.0";

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = with hareThirdParty; [
    hare-ev
    hare-message
    hareHook
    scdoc
  ];

  src = fetchFromSourcehut {
    owner = "~sircmpwn";
    repo = finalAttrs.pname;
    hash = "sha256-P6h5V3LCm706je5le9Lz81QAETIm9Fnz2NpixatXoLU=";
    rev = finalAttrs.version;
  };

  installFlags = [ "PREFIX=${placeholder "out"}" ];

  postInstall = ''
    make install-systemd SYSCONFDIR=$out
  '';

  meta = {
    description = "A decentralized message publication and distribution system that uses your feet";
    maintainers = with lib.maintainers; [ zaphyra ];
    mainProgram = "sneakerd";
    inherit (hareHook.meta) platforms badPlatforms;
  };

})
