{
  lib,
  stdenv,
  fetchFromGitHub,
  ocaml,
  findlib,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  version = "2.9.4";
  pname = "ocaml${ocaml.version}-camlpdf";

  src = fetchFromGitHub {
    owner = "johnwhitington";
    repo = "camlpdf";
    tag = "v${finalAttrs.version}";
    hash = "sha256-9wLxd/DObCNdid0XoWHXk7mhebBQhAtDgAWYVBaVHHs=";
  };

  nativeBuildInputs = [
    ocaml
    findlib
  ];

  strictDeps = true;

  preInstall = ''
    mkdir -p $out/lib/ocaml/${ocaml.version}/site-lib/stublibs
  '';

  passthru.updateScript = nix-update-script { };

  __structuredAttrs = true;

  meta = {
    description = "OCaml library for reading, writing and modifying PDF files";
    homepage = "https://github.com/johnwhitington/camlpdf";
    changelog = "https://github.com/johnwhitington/camlpdf/blob/${finalAttrs.src.rev}/CHANGES.md";
    license = lib.licenses.lgpl21Plus;
    maintainers = with lib.maintainers; [ vbgl ];
    teams = with lib.teams; [ ngi ];
    broken = lib.versionOlder ocaml.version "4.10";
  };
})
