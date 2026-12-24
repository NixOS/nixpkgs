{
  git,
  stdenv,
  buildPackages,
  curl,
  curlMinimal,
  ...
}@args:
git.override (
  {
    withManual = false;
    osxkeychainSupport = false;
    pythonSupport = false;
    perlSupport = false;
    withpcre2 = false;
    cargo = buildPackages.cargo.override { auditable = false; gitMinimal = null; }; # Break various Cargo->Git chains
    curl = if stdenv.hostPlatform.isFreeBSD then curlMinimal else curl; # Needed for FreeBSD bootstrap
  }
  // removeAttrs args [
    "git"
    "cargo"
    "curl"
    "curlMinimal"
  ]
)
