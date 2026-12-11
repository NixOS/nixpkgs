{
  lib,
  zstd,
  libgit2,
  pkg-config,
  rustPlatform,
  fetchFromGitHub,
  nixosTests,
  versionCheckHook,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "static-web-server";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "2.44.2";
=======
<<<<<<< HEAD
  version = "2.44.2";
=======
  version = "2.44.4";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "2.44.4";
=======
  version = "2.44.2";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "static-web-server";
    repo = "static-web-server";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-jCIYDYB/6Kc+kksArEcHi3WmknqMiN7SRrdXlYQVewY=";
  };

  cargoHash = "sha256-+JRqpgNk53aITS1hEMnmSIet1Lga3rUBK5IQbAyuNZg=";
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-R8XTmbsYF11JGoIOOp575hy0J/mD/1Ou5eYLSyVfcL0=";
  };

  cargoHash = "sha256-Inu6B415lHVfzv7pW3bfRSx3QXJoKnZ7HWpXXPrCS5o=";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    hash = "sha256-jCIYDYB/6Kc+kksArEcHi3WmknqMiN7SRrdXlYQVewY=";
  };

  cargoHash = "sha256-+JRqpgNk53aITS1hEMnmSIet1Lga3rUBK5IQbAyuNZg=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [
    zstd
    libgit2
  ];

  # static-web-server already has special handling for files with modification
  # time = Unix epoch, but the nix store is Unix epoch + 1 second.
  patches = [ ./include-unix-time-plus-one.diff ];

  # Some tests which implicitly relied on the above behavior now break.
  # Force an mtime update to everything except symbolic inks to fix.
  postUnpack = ''
    find . -not -type l -exec touch -m {} +
  '';

  # Need to copy in the systemd units for systemd.packages to discover them
  postInstall = ''
    install -Dm444 -t $out/lib/systemd/system/ systemd/static-web-server.{service,socket}
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru = {
    updateScript = nix-update-script { };
    tests = {
      inherit (nixosTests) static-web-server;
    };
  };

  meta = {
    description = "A cross-platform, high-performance and asynchronous web server for static files-serving";
    homepage = "https://static-web-server.net/";
    changelog = "https://github.com/static-web-server/static-web-server/blob/v${finalAttrs.version}/CHANGELOG.md";
    license =
      with lib.licenses;
      OR [
        mit
        asl20
      ];
    maintainers = with lib.maintainers; [
      misilelab
      progrm_jarvis
    ];
    mainProgram = "static-web-server";
  };
})
