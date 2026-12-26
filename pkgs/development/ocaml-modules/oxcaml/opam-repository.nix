# The OxCaml compatibility patches live in oxcaml/opam-repository; they are
# referenced by path rather than vendored.
{ fetchFromGitHub }:

let
  src = fetchFromGitHub {
    owner = "oxcaml";
    repo = "opam-repository";
    rev = "5ff118a6d20fc726ca45ec51f8b2d72428c096dd";
    hash = "sha256-r3HA9NswAxEwEylQvdIDz5foEoWAVqieu57zbHoD19Q=";
  };
in
{
  inherit src;
  patchesFor = { dir, patches }: map (name: "${src}/packages/${dir}/files/${name}") patches;
}
