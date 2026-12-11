{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  openssl,
  versionCheckHook,
  writableTmpDirAsHomeHook,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "hindsight-cli";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1.3.1";
=======
<<<<<<< HEAD
  version = "1.3.1";
=======
  version = "1.3.2";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.3.2";
=======
  version = "1.3.1";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "vectorize-io";
    repo = "hindsight";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-8sRDvbhM2fR+OVvSm8r4EQoRcfEubZNUMAEXiXzWcaQ=";
=======
<<<<<<< HEAD
    hash = "sha256-8sRDvbhM2fR+OVvSm8r4EQoRcfEubZNUMAEXiXzWcaQ=";
=======
    hash = "sha256-fDQmP7f7MBYgIRxwC6+5JR1ZAh+RQzCdBmoi9S1o9es=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-fDQmP7f7MBYgIRxwC6+5JR1ZAh+RQzCdBmoi9S1o9es=";
=======
    hash = "sha256-8sRDvbhM2fR+OVvSm8r4EQoRcfEubZNUMAEXiXzWcaQ=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  cargoRoot = "hindsight-cli";
  buildAndTestSubdir = finalAttrs.cargoRoot;

  # Upstream does not commit a Cargo.lock for the CLI.
  cargoLock.lockFile = ./Cargo.lock;

  postPatch = ''
    ln -s ${./Cargo.lock} hindsight-cli/Cargo.lock
  '';

  nativeBuildInputs = [ pkg-config ];
  buildInputs = [ openssl ];

  nativeCheckInputs = [ writableTmpDirAsHomeHook ];

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--generate-lockfile"
      "--lockfile-metadata-path"
      "hindsight-cli"
    ];
  };

  meta = {
    description = "Command-line client for Hindsight, a long-term memory system for AI agents";
    homepage = "https://hindsight.vectorize.io";
    changelog = "https://github.com/vectorize-io/hindsight/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ brudel ];
    mainProgram = "hindsight";
  };
})
