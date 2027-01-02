{
  haskell,
  haskellPackages,
}:

haskell.lib.compose.justStaticExecutables haskellPackages.pinboard-notes-backup
