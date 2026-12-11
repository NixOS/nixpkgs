{
  lib,
  rustPlatform,
  fetchCrate,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "cargo-hack";
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  version = "0.6.47";

  src = fetchCrate {
    inherit (finalAttrs) pname version;
    hash = "sha256-iKFGQ7A1JJMQojdRslzjHNKl2v2QVw3RnWoWsYYckJo=";
  };

  cargoHash = "sha256-TCyHpRIvi8CUPra+l6YRJb4vrrm6y92zaUssPj+wwpw=";
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
  version = "0.6.48";

  src = fetchCrate {
    inherit (finalAttrs) pname version;
    hash = "sha256-lrcnpSyXyfWpU6uvpGReoQXolXFzzxU3Vy5BVOS/ZtI=";
  };

  cargoHash = "sha256-io4NJ7QA1p99hrkNvboSAvr1rdPKSUJpv0//gSbQedE=";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  version = "0.6.47";

  src = fetchCrate {
    inherit (finalAttrs) pname version;
    hash = "sha256-iKFGQ7A1JJMQojdRslzjHNKl2v2QVw3RnWoWsYYckJo=";
  };

  cargoHash = "sha256-TCyHpRIvi8CUPra+l6YRJb4vrrm6y92zaUssPj+wwpw=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  # some necessary files are absent in the crate version
  doCheck = false;

  # versionCheckHook doesn't support multiple arguments yet
  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck
    $out/bin/cargo-hack hack --version | grep -F 'cargo-hack ${finalAttrs.version}'
    runHook postInstallCheck
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Cargo subcommand to provide various options useful for testing and continuous integration";
    mainProgram = "cargo-hack";
    homepage = "https://github.com/taiki-e/cargo-hack";
    changelog = "https://github.com/taiki-e/cargo-hack/blob/v${finalAttrs.version}/CHANGELOG.md";
    license =
      with lib.licenses;
      OR [
        asl20
        mit
      ];
    maintainers = with lib.maintainers; [ defelo ];
  };
})
