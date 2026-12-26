{
  stdenv,
  lib,
  haskell,
  haskellPackages,
}:

# TODO: Erroneous references to GHC on aarch64-darwin: https://github.com/NixOS/nixpkgs/issues/318013
(if stdenv.hostPlatform.isDarwin then lib.id else haskell.lib.compose.justStaticExecutables)
  haskellPackages.matterhorn
