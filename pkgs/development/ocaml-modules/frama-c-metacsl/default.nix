{
  lib,
  buildDunePackage,
  dune-site,
  fetchFromGitLab,
  frama-c,
  withDeduce ? true,
  swi-prolog,
}:

buildDunePackage (finalAttrs: {
  pname = "frama-c-metacsl";
  version = "0.12";

  __structuredAttrs = true;

  minimalOCamlVersion = "4.14";

  src = fetchFromGitLab {
    domain = "git.frama-c.com";
    owner = "pub";
    repo = "meta";
    rev = finalAttrs.version;
    hash = "sha256-tTOnkjpLmavniOZwzLfrzIyvLRZkw6PoC4H2a6V458k=";
  };

  propagatedBuildInputs = [
    dune-site
    frama-c
  ]
  ++ lib.optional withDeduce swi-prolog;

  postPatch =
    if withDeduce then
      ''
        patchShebangs --host deduce/run.pl
      ''
    else
      ''
        sed -i 's/(deduce[^)]*)//' dune
      '';

  meta = {
    description = "Frama-C plugin for verification of high-level ACSL requirements";
    homepage = "https://frama-c.com/fc-plugins/metacsl.html";
    license = with lib.licenses; [ lgpl21Only ] ++ lib.optional withDeduce gpl3Only;
    maintainers = with lib.maintainers; [ luc65r ];
  };
})
