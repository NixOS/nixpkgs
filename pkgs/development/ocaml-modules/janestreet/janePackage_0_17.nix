{
  lib,
  fetchFromGitHub,
  buildDunePackage,
  defaultVersion ? "0.17.0",
}:

{
  pname,
  version ? defaultVersion,
  hash,
  # A commit to build instead of the `v${version}` tag.
  rev ? null,
  minimalOCamlVersion ? "5.1",
  doCheck ? true,
  buildInputs ? [ ],
  ...
}@args:

buildDunePackage (
  removeAttrs args [ "rev" ]
  // {
    inherit version buildInputs;

    inherit minimalOCamlVersion;

    src = fetchFromGitHub (
      {
        owner = "janestreet";
        repo = pname;
        sha256 = hash;
      }
      // (if rev == null then { tag = "v${version}"; } else { inherit rev; })
    );

    inherit doCheck;

    meta = {
      license = lib.licenses.mit;
      homepage = "https://github.com/janestreet/${pname}";
    }
    // args.meta;
  }
)
