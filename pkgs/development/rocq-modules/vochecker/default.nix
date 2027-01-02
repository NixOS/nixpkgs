{
  lib,
  mkRocqDerivation,
  rocq-core,
  metarocq-unstable,
  version ? null,
}:

let
  vochecker = mkRocqDerivation {
    pname = "vochecker";
    owner = "MetaRocq";
    repo = "vo-checker";
    opam-name = "rocq-metarocq-vo-checker";

    inherit version;
    defaultVersion = if rocq-core.rocq-version == "9.1" then "unstable-2026-12-12" else null;
    release."unstable-2026-12-12" = {
      rev = "0034793c959e53458d4acc29efb513d66e9fa9cd";
      hash = "sha256-nGLm7orvc9xFmDr2qRUT8sJq6L3L5oPcYHvl+H5esRE=";
    };

    useDune = true;
    propagatedBuildInputs = [ metarocq-unstable.safechecker ];

    # Dune installs both executables from the same extraction.
    outputs = [
      "out"
      "voreader"
    ];
    postInstall = ''
      moveToOutput bin/voreader "$voreader"
    '';

    passthru.reader = vochecker.voreader // {
      meta = vochecker.meta // {
        mainProgram = "voreader";
      };
    };

    meta = {
      description = "Verified reader, writer and checker for Rocq .vo files";
      mainProgram = "vochk";
      maintainers = with lib.maintainers; [
        womeier
        cohencyril
      ];
      license = lib.licenses.mit;
    };
  };
in
vochecker
