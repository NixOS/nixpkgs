{
  lib,
  buildDunePackage,
  fetchFromGitLab,
  frama-c,
}:

buildDunePackage (finalAttrs: {
  pname = "frama-c-typestates";
  version = "0.0.2-beta";

  __structuredAttrs = true;

  minimalOCamlVersion = "5.2";

  src = fetchFromGitLab {
    domain = "git.frama-c.com";
    owner = "pub";
    repo = "typestates";
    rev = finalAttrs.version;
    hash = "sha256-iZi27VHqRDJbxA4se90FmPJxEUawAj5h+LksavveXFY=";
  };

  propagatedBuildInputs = [
    frama-c
  ];

  meta = {
    description = "Frama-C plugin for specifying and verifying typestates properties";
    homepage = "https://frama-c.com/fc-plugins/typestates.html";
    license = lib.licenses.lgpl21Only;
    maintainers = with lib.maintainers; [ luc65r ];
  };
})
