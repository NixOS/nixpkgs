{
  lib,
  fetchurl,
  buildDunePackage,
  liquidsoap,
}:

buildDunePackage (finalAttrs: {
  pname = "csexp";
  version = "1.6.0";

  src = fetchurl {
    url = "https://github.com/ocaml-dune/csexp/releases/download/${finalAttrs.version}/csexp-${finalAttrs.version}.tbz";
    hash = "sha256-g82F86+dN9LaaCBc9erTTzR85FGMxQcFkT+oRLJFAqU=";
  };

  passthru.tests = {
    inherit liquidsoap;
  };

  meta = {
    description = "Minimal support for Canonical S-expressions";
    homepage = "https://github.com/ocaml-dune/csexp";
    changelog = "https://github.com/ocaml-dune/csexp/raw/${finalAttrs.version}/CHANGES.md";
    license = lib.licenses.mit;
    maintainers = [ ];
  };
})
