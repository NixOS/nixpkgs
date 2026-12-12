# https://codeberg.org/guix/guix/src/commit/fccd7554669ed49178948c75b9e5bbdc8d7265ad/gnu/packages/patches/
{ fetchpatch }:
let
  guixPatchesCommit = "fccd7554669ed49178948c75b9e5bbdc8d7265ad";
in
name: sha256:
fetchpatch {
  inherit name sha256;
  url = "https://codeberg.org/guix/guix/raw/commit/${guixPatchesCommit}/gnu/packages/patches/${name}";
}
