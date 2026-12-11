{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
  writableTmpDirAsHomeHook,
  versionCheckHook,
}:

buildGoModule (finalAttrs: {
  pname = "vulncheck";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1.4.0";
=======
<<<<<<< HEAD
  version = "1.4.0";
=======
  version = "1.4.1";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.4.1";
=======
  version = "1.4.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "vulncheck-oss";
    repo = "cli";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-lZj6g+RJTs1aPYCFAjFPG/pREsBe9mnzUFTuQuKfjzs=";
=======
<<<<<<< HEAD
    hash = "sha256-lZj6g+RJTs1aPYCFAjFPG/pREsBe9mnzUFTuQuKfjzs=";
=======
    hash = "sha256-KlhwAw0FpYsmaBmfA7Y0K62INMBWCKOVMUS9S1/D254=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-KlhwAw0FpYsmaBmfA7Y0K62INMBWCKOVMUS9S1/D254=";
=======
    hash = "sha256-lZj6g+RJTs1aPYCFAjFPG/pREsBe9mnzUFTuQuKfjzs=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  subPackages = [ "cmd/vulncheck/" ];

  vendorHash = "sha256-kH0a2GN8+vuFO01y/hsl4xaMkUJfAmXDppwVRoCnxXA=";

  nativeCheckInputs = [ writableTmpDirAsHomeHook ];

  nativeInstallCheckInputs = [ versionCheckHook ];

  ldflags = [
    "-s"
    "-X=github.com/vulncheck-oss/cli/internal/build.Version=${finalAttrs.version}"
    "-X=github.com/vulncheck-oss/cli/internal/build.Date=1970-01-01T00:00:00Z"
  ];

  doInstallCheck = true;

  versionCheckProgramArg = [ "version" ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Command line tool for VulnCheck";
    homepage = "https://github.com/vulncheck-oss/cli";
    changelog = "https://github.com/vulncheck-oss/cli/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ fab ];
    mainProgram = "vulncheck";
  };
})
