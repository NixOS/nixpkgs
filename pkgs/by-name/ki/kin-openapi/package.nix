{
  lib,
  fetchFromGitHub,
  buildGoModule,
}:
buildGoModule (finalAttrs: {
  pname = "kin-openapi";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0.153.0";
  vendorHash = "sha256-JBI8l/nFkLXWGUekvvTJBhbur2f4qcEpNBxN2E5cuEs=";
=======
<<<<<<< HEAD
  version = "0.153.0";
  vendorHash = "sha256-JBI8l/nFkLXWGUekvvTJBhbur2f4qcEpNBxN2E5cuEs=";
=======
  version = "0.154.0";
  vendorHash = "sha256-zN32suHSSjG1HNgCp6Ks331wFX1VzskeVTDaR39sRD0=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0.154.0";
  vendorHash = "sha256-zN32suHSSjG1HNgCp6Ks331wFX1VzskeVTDaR39sRD0=";
=======
  version = "0.153.0";
  vendorHash = "sha256-JBI8l/nFkLXWGUekvvTJBhbur2f4qcEpNBxN2E5cuEs=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "getkin";
    repo = "kin-openapi";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-/+6UYZxw/yp0iVbOMAg22hpd9fB90robvM68OPfwtWQ=";
=======
<<<<<<< HEAD
    hash = "sha256-/+6UYZxw/yp0iVbOMAg22hpd9fB90robvM68OPfwtWQ=";
=======
    hash = "sha256-jwohVy6/wR0gxHIRiaOYOe9YHqd2Vi/606RRYT8uyN4=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-jwohVy6/wR0gxHIRiaOYOe9YHqd2Vi/606RRYT8uyN4=";
=======
    hash = "sha256-/+6UYZxw/yp0iVbOMAg22hpd9fB90robvM68OPfwtWQ=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  checkFlags =
    let
      # Skip tests that require network access
      skippedTests = [
        "TestExtraSiblingsInRemoteRef"
        "TestIssue495WithDraft04"
      ];
    in
    [ "-skip=^${builtins.concatStringsSep "$|^" skippedTests}$" ];

  subPackages = [ "cmd/validate" ];

  meta = {
    mainProgram = "validate";
    description = "Command line tool to validation openapi3 documents";
    homepage = "https://github.com/getkin/kin-openapi";
    changelog = "https://github.com/getkin/kin-openapi/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers._6543 ];
  };
})
