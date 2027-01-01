{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "papeer";
  version = "0.9.2";

  src = fetchFromGitHub {
    owner = "lapwat";
    repo = "papeer";
    rev = "v${finalAttrs.version}";
    hash = "sha256-tS21nrjgzwqQbbaoPl5fzGCjvuay5Hm2OgBLPqKGVlE=";
  };

  vendorHash = "sha256-9IiJ3hdQgscYSkLcFBHlkDCftKq0w69XDsnt2Sref0w=";

  doCheck = false; # uses network

  meta = {
    description = "Convert websites into ebooks and markdown";
    mainProgram = "papeer";
    homepage = "https://papeer.tech/";
    license = lib.licenses.gpl3Plus;
  };
})
