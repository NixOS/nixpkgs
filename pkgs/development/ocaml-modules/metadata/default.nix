{
  lib,
  buildDunePackage,
  fetchFromGitHub,
}:

buildDunePackage (finalAttrs: {
  pname = "metadata";
  version = "0.3.3";

  src = fetchFromGitHub {
    owner = "savonet";
    repo = "ocaml-metadata";
    tag = "v${finalAttrs.version}";
    hash = "sha256-yJ1dtA0eAChkVMViV4Yak3u+pY9X1GP+SlFVxr/C0bs=";
  };

  minimalOCamlVersion = "4.14";

  meta = {
    homepage = "https://github.com/savonet/ocaml-metadata";
    description = "Library to read metadata from files in various formats";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ dandellion ];
  };
})
