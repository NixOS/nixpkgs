{
  lib,
  stdenv,
  fetchFromGitHub,
  buildGo127Module,
  buildPackages,
  installShellFiles,
  writableTmpDirAsHomeHook,
}:

buildGo127Module (finalAttrs: {
  pname = "circleci-cli";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1.20.0";
=======
<<<<<<< HEAD
  version = "1.20.0";
=======
  version = "1.23.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.23.0";
=======
  version = "1.20.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "CircleCI-Public";
    repo = "circleci-cli";
    rev = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    sha256 = "sha256-l1RJ9pB5BRSBzhuAV/Fe6Z7Of4SygsEKDeaydcivSY0=";
  };

  vendorHash = "sha256-cABsIdsrAYbP7YZtDIMHFaofNgxRerx0dBg7wX9W6cs=";
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
    sha256 = "sha256-vyT0JDbyXsT5uFGHd5WGDa3hJYuZlgtWg2XKCGh1fTY=";
  };

  vendorHash = "sha256-2KTK8Xp2ZBRGJImko0j/HG9S21g6t6Q9RNarQiSMBjw=";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    sha256 = "sha256-l1RJ9pB5BRSBzhuAV/Fe6Z7Of4SygsEKDeaydcivSY0=";
  };

  vendorHash = "sha256-cABsIdsrAYbP7YZtDIMHFaofNgxRerx0dBg7wX9W6cs=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  subPackages = [ "cmd/circleci" ];

  nativeBuildInputs = [
    installShellFiles
    writableTmpDirAsHomeHook
  ];

  doCheck = false;

  ldflags = [
    "-s"
    "-w"
    "-X main.version=${finalAttrs.version}"
  ];

  postInstall = lib.optionalString (stdenv.hostPlatform.emulatorAvailable buildPackages) (
    let
      emulator = stdenv.hostPlatform.emulator buildPackages;
    in
    ''
      installShellCompletion --cmd circleci \
        --bash <(${emulator} $out/bin/circleci completion bash) \
        --zsh <(${emulator} $out/bin/circleci completion zsh) \
        --fish <(${emulator} $out/bin/circleci completion fish)

      ${emulator} $out/bin/circleci man --output $TMPDIR/circleci.1
      installManPage $TMPDIR/circleci.1
    ''
  );

  meta = {
    # Box blurb edited from the AUR package circleci-cli
    description = ''
      Command to enable you to reproduce the CircleCI environment locally and
      run jobs as if they were running on the hosted CircleCI application.
    '';
    maintainers = with lib.maintainers; [ stig ];
    mainProgram = "circleci";
    license = lib.licenses.mit;
    homepage = "https://cli.circleci.com";
  };
})
