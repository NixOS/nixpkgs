{
  lib,
  buildDunePackage,
  fetchFromGitLab,
  ocaml,
}:

buildDunePackage (finalAttrs: {
  pname = "memprof-limits";
  version = "0.2.1";

  src = fetchFromGitLab {
    owner = "gadmm";
    repo = "memprof-limits";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Pmuln5TihPoPZuehZlqPfERif6lf7O+0454kW9y3aKc=";
  };
  nativeBuildInputs = [ cppo ];

  minimalOCamlVersion = "4.12";

  meta = {
    homepage = "https://ocaml.org/p/memprof-limits/latest";
    description = "Memory limits, allocation limits, and thread cancellation for OCaml";
    license = lib.licenses.lgpl3;
    maintainers = with lib.maintainers; [ alizter ];
    broken = !(lib.versionOlder ocaml.version "5.0.0");
  };
})
