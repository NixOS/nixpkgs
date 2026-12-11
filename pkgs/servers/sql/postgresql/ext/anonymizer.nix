{
  cargo-pgrx_0_19_0,
  fetchFromGitLab,
  jitSupport,
  lib,
  nixosTests,
  nix-update-script,
  postgresql,
  buildPgrxExtension,
  runtimeShell,
}:

buildPgrxExtension (finalAttrs: {
  pname = "postgresql_anonymizer";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "3.3.2";
=======
<<<<<<< HEAD
  version = "3.3.2";
=======
  version = "3.4.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "3.4.0";
=======
  version = "3.3.2";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitLab {
    owner = "dalibo";
    repo = "postgresql_anonymizer";
    tag = finalAttrs.version;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-5HvqQKdE/VhbtQCUJhUo/Ztkuw21xT/0hbd2Y2Ajdc0=";
=======
<<<<<<< HEAD
    hash = "sha256-5HvqQKdE/VhbtQCUJhUo/Ztkuw21xT/0hbd2Y2Ajdc0=";
=======
    hash = "sha256-Vqf6uPt4eCyxu2ABvo/EjY8U7ZGHOKX4N+Zz5C0oLEI=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-Vqf6uPt4eCyxu2ABvo/EjY8U7ZGHOKX4N+Zz5C0oLEI=";
=======
    hash = "sha256-5HvqQKdE/VhbtQCUJhUo/Ztkuw21xT/0hbd2Y2Ajdc0=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  inherit postgresql;
  cargo-pgrx = cargo-pgrx_0_19_0;
<<<<<<< HEAD
<<<<<<< HEAD
  cargoHash = "sha256-pPe9zYWH3ihTyRXz2EKR/c6l0bwdCZZyOqVZz6Sw2qw=";
=======
<<<<<<< HEAD
  cargoHash = "sha256-pPe9zYWH3ihTyRXz2EKR/c6l0bwdCZZyOqVZz6Sw2qw=";
=======
  cargoHash = "sha256-Hp84CjENkWfqZqZZbln3DPvzwJtbMUg2iaN5Fey+/I8=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  cargoHash = "sha256-Hp84CjENkWfqZqZZbln3DPvzwJtbMUg2iaN5Fey+/I8=";
=======
  cargoHash = "sha256-pPe9zYWH3ihTyRXz2EKR/c6l0bwdCZZyOqVZz6Sw2qw=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  # Tries to copy extension into postgresql's store path.
  doCheck = false;

  # the pg_config view is empty in nixpkgs, so anon.init() cannot locate its data
  postPatch = ''
    substituteInPlace sql/init.sql \
      --replace-fail "SELECT setting AS sharedir" "SELECT '$out/share/postgresql' AS sharedir" \
      --replace-fail "FROM pg_catalog.pg_config" "" \
      --replace-fail "WHERE name = 'SHAREDIR'" ""
  '';

  # data loaded by anon.init(), installed by upstream's Makefile
  postInstall = ''
    install -Dm644 -t $out/share/postgresql/extension/anon data/*.csv data/en_US/fake/*.csv
  '';

  passthru = {
    tests = nixosTests.postgresql.anonymizer.passthru.override postgresql;
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Extension to mask or replace personally identifiable information (PII) or commercially sensitive data from a PostgreSQL database";
    homepage = "https://postgresql-anonymizer.readthedocs.io/en/stable/";
    changelog = "https://gitlab.com/dalibo/postgresql_anonymizer/-/blob/${finalAttrs.version}/CHANGELOG.md";
    maintainers = with lib.maintainers; [
      leona
      osnyx
      anish
    ];
    license = lib.licenses.postgresql;
  };
})
