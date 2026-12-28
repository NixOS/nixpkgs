{ radicle-node }:

radicle-node.override {
  version = "1.11.0";
  srcHash = "sha256-HhhCCUqmgrqnEyHB9JNr4tJsMTaTTVIYuLWLrNl1n0Q=";
  cargoHash = "sha256-GepbFRGdaIR9YQjJzq0Toguds0VVu0MUTZ0H7V1oPak=";
  updateScriptExtraArgs = [
    "--version=unstable"
    "--override-filename=pkgs/by-name/ra/radicle-node-unstable/package.nix"
  ];
}
