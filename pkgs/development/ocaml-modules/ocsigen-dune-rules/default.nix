{
  lib,
  fetchurl,
  buildDunePackage,
  cmdliner,
}:

buildDunePackage (finalAttrs: {
  pname = "ocsigen-dune-rules";
  version = "1.0.0";

  minimalOCamlVersion = "4.14";

  src = fetchurl {
    url = "https://github.com/ocsigen/ocsigen-dune-rules/releases/download/${finalAttrs.version}/ocsigen-dune-rules-${finalAttrs.version}.tbz";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-WxyHYSIESGHeqSOeut3X14kRFd2jz1o34qtBe9bI3bo=";
=======
<<<<<<< HEAD
    hash = "sha256-WxyHYSIESGHeqSOeut3X14kRFd2jz1o34qtBe9bI3bo=";
=======
    hash = "sha256-GZMvy5irs+36EkQdYKrO3GPcOwnc9c/E5RndzlKTdO4=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-GZMvy5irs+36EkQdYKrO3GPcOwnc9c/E5RndzlKTdO4=";
=======
    hash = "sha256-WxyHYSIESGHeqSOeut3X14kRFd2jz1o34qtBe9bI3bo=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  buildInputs = [ cmdliner ];

  meta = {
    license = lib.licenses.mit;
    description = "Generate Dune rules for building a client/server application or library";
    homepage = "https://github.com/ocsigen/ocsigen-dune-rules/";
    maintainers = [ lib.maintainers.vbgl ];
  };
})
