# OxCaml package scope

`oxcamlPackages` is a `mkOcamlPackages` scope built against
[OxCaml](https://oxcaml.org). OxCaml's mode system and extended Parsetree break
a number of libraries, so only these packages are known to build: every
package defined in `./overrides.nix`, plus `dune_3`.

The scope is not `recurseIntoAttrs`, so these packages are not in the binary
cache. `merlin` does not build: OxCaml needs its own.

## Patches

The OxCaml compatibility patches come from
[oxcaml/opam-repository](https://github.com/oxcaml/opam-repository), pinned in
`./opam-repository.nix`, and are applied exactly as its recipes list them
(`./patch-sets.nix`). Each recipe used is the newest that accepts the packaged
`oxcaml`.

## Adding a package

Prefer `prev.<pkg>.overrideAttrs` with the oxopam patches (`withPatches`) over
redefining it. Propagate every library its dune files name: dune records the
full library closure, so a missing one fails downstream as
`Library "X" not found`.
