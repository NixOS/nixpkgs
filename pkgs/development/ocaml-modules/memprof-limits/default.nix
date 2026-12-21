{
  lib,
  buildDunePackage,
  fetchFromGitLab,
  ocaml,
  cppo,
}:

buildDunePackage (finalAttrs: {
  pname = "memprof-limits";
  version = "0.3.0";

  src = fetchFromGitLab {
    owner = "gadmm";
    repo = "memprof-limits";
    tag = "v${finalAttrs.version}";
    hash = "sha256-k/uB1jDQtE/PkVPU8zg8cpOmlPttTWVpKerQ0HuWfuI=";
  };
  nativeBuildInputs = [ cppo ];

  minimalOCamlVersion = "4.12";

  meta = {
    homepage = "https://ocaml.org/p/memprof-limits/latest";
    description = "Memory limits, allocation limits, and thread cancellation for OCaml";
    license = lib.licenses.lgpl3;
    maintainers = with lib.maintainers; [ alizter ];
    broken = lib.versionAtLeast ocaml.version "5.0" && lib.versionOlder ocaml.version "5.3";
  };
})
