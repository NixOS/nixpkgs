{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
}:

buildGoModule (finalAttrs: {
  pname = "exhaustive";
  version = "0.18.0";

  src = fetchFromGitHub {
    owner = "nishanths";
    repo = "exhaustive";
    rev = "v${finalAttrs.version}";
    hash = "sha256-LI148NpQcPmjqIgV2/JTPB8ZVX7Lqb+wfaz7IQxDMz4=";
  };

  vendorHash = "sha256-ROrDSliu4iypRrDl+B+9b0tNDEYgQ2z7bmEL3O1P2Ro=";

  # Script tests expect the binary next to them, and -mod=vendor from GOFLAGS
  # breaks the testdata modules, which have no vendor directories.
  preCheck = ''
    ln -s $GOPATH/bin/exhaustive cmd/exhaustive/exhaustive-scripttest
    export GOFLAGS="''${GOFLAGS//-mod=vendor/}"
  '';

  ldflags = [
    "-s"
    "-w"
  ];

  passthru = {
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Check exhaustiveness of switch statements of enum-like constants in Go code";
    mainProgram = "exhaustive";
    homepage = "https://github.com/nishanths/exhaustive";
    license = lib.licenses.bsd2;
    maintainers = with lib.maintainers; [ meain ];
  };
})
