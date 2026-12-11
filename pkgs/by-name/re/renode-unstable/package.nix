{
  dotnetCorePackages,
  fetchFromGitHub,
  lib,
  renode,
  writeShellScript,
}:

let
  nugetDeps = map dotnetCorePackages.fetchNupkg (lib.importJSON ./deps.json);
in
renode.overrideAttrs (
  finalAttrs: old: {
    pname = "renode-unstable";
    version = "1.17.1-unstable-2026-12-11";
    pos = __curPos;

    src = fetchFromGitHub {
      owner = "renode";
      repo = "renode";
      rev = "9635e0025820a44d27aa35419754b96378b66059";
      hash = "sha256-sdlwrfuXRMDhMR075YLna60cXLhZM3BTsRcqbr0CKhQ=";
      fetchSubmodules = true;
    };

    buildInputs = lib.subtractLists old.passthru.nugetDeps old.buildInputs ++ nugetDeps;

    passthru = old.passthru // {
      inherit nugetDeps;
      fetch-deps = writeShellScript "${finalAttrs.finalPackage.name}-fetch-deps" ''
        exec ${old.passthru.fetch-deps} "''${1:-${toString ./deps.json}}"
      '';
      updateScript = ./update.sh;
    };
  }
)
