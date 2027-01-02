{
  lib,
  buildDunePackage,
  fetchurl,
  lwt_ppx,
  base64,
  hmap,
  lwt,
  ptime,
  uri,
}:

buildDunePackage (finalAttrs: {
  pname = "dream-pure";
  version = "2.0.0";

  minimalOCamlVersion = "4.13";

  src = fetchurl {
    url = "https://github.com/camlworks/dream/releases/download/${finalAttrs.version}/dream-${finalAttrs.version}.tbz";
    hash = "sha256-MAI179MiB6eUhnODu/lYzkFNH8qPvd+eybNBp39/psg=";
  };

  buildInputs = [ lwt_ppx ];

  propagatedBuildInputs = [
    base64
    hmap
    lwt
    ptime
    uri
  ];

  meta = {
    description = "Shared HTTP types for Dream (server) and Hyper (client)";
    homepage = "https://camlworks.github.io/dream/";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.vbgl ];
  };
})
