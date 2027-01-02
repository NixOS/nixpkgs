{
  stdenvNoCC,
  callPackage,
  # Linux exclusive
  commandLineArgs ? "",
  ...
}@args:
if stdenvNoCC.hostPlatform.isDarwin then
  callPackage ./darwin/package.nix (
    removeAttrs args [
      "callPackage"
      "commandLineArgs"
    ]
  )
else
  callPackage ./linux/package.nix (removeAttrs args [ "callPackage" ])
