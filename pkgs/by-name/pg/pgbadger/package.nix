{
  perlPackages,
  bzip2,
  fetchFromGitHub,
  lib,
  nix-update-script,
  pgbadger,
  testers,
  which,
}:

perlPackages.buildPerlPackage rec {
  pname = "pgbadger";
  version = "13.4";

  src = fetchFromGitHub {
    owner = "darold";
    repo = "pgbadger";
    tag = "v${version}";
    hash = "sha256-QYAGP/lUXtHGCirIJHUyrRP1ZADL52rfM4QYZvG5EH8=";
  };

  postPatch = ''
    patchShebangs ./pgbadger
  '';

  outputs = [ "out" ];

  env.PERL_MM_OPT = "INSTALL_BASE=${placeholder "out"}";

  buildInputs = [
    perlPackages.JSONXS
    perlPackages.PodMarkdown
    perlPackages.TextCSV_XS
  ];

  nativeCheckInputs = [
    bzip2
    which
  ];

  passthru = {
    tests.version = testers.testVersion {
      inherit version;
      command = "${lib.getExe pgbadger} --version";
      package = pgbadger;
    };
    updateScript = nix-update-script { };
  };

  meta = {
    homepage = "https://github.com/darold/pgbadger";
    description = "Fast PostgreSQL Log Analyzer";
    changelog = "https://github.com/darold/pgbadger/raw/v${version}/ChangeLog";
    license = lib.licenses.postgresql;
    maintainers = with lib.maintainers; [ kamadorueda ];
    mainProgram = "pgbadger";
  };
}
