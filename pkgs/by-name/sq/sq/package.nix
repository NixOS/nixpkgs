{
  lib,
  stdenv,
  buildGoModule,
  duckdb,
  fetchFromGitHub,
  installShellFiles,
  sqlite,
  testers,
  sq,
}:

buildGoModule (finalAttrs: {
  __structuredAttrs = true;

  pname = "sq";
  version = "0.56.1";

  src = fetchFromGitHub {
    owner = "neilotoole";
    repo = "sq";
    tag = "v${finalAttrs.version}";
    hash = "sha256-STLjDO9UyxfAOyCf3aFLbpxjedpNFyFnl5TmU+tSeHA=";
  };

  vendorHash = "sha256-LUS8EJvoP/q8ckuOfc+7XNzxqesatG0EnrUXri71jyI=";

  proxyVendor = true;

  subPackages = [ "." ];

  nativeBuildInputs = [ installShellFiles ];

  buildInputs = [
    duckdb
    sqlite
  ];

  # Some tests violates sandbox constraints.
  doCheck = false;

  tags = [
    "sqlite_vtable"
    "sqlite_stat4"
    "sqlite_fts5"
    "sqlite_introspect"
    "sqlite_json"
    "sqlite_math_functions"
  ];

  ldflags = [
    "-s"
    "-X=github.com/neilotoole/sq/cli/buildinfo.Version=v${finalAttrs.version}"
    "-X=github.com/neilotoole/sq/cli/buildinfo.Commit=${finalAttrs.src.rev}"
    "-X=github.com/neilotoole/sq/cli/buildinfo.Timestamp=1970-01-01T00:00:00Z"
  ];

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    for sh in bash fish zsh; do
      installShellCompletion --cmd sq --$sh <($out/bin/sq completion $sh)
    done
  '';

  passthru.tests = {
    version = testers.testVersion {
      package = sq;
      version = "v${finalAttrs.version}";
    };
  };

  meta = {
    description = "Swiss army knife for data";
    homepage = "https://sq.io/";
    changelog = "https://github.com/neilotoole/sq/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ iamanaws ];
    mainProgram = "sq";
  };
})
