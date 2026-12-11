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
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
    broken = lib.versionAtLeast ocaml.version "5.0" && lib.versionOlder ocaml.version "5.3";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    broken = lib.versionAtLeast ocaml.version "5.0" && lib.versionOlder ocaml.version "5.3";
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };
})
