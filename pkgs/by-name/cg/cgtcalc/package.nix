{
  fetchFromGitHub,
  lib,
  nix-update-script,
  stdenv,
  swift,
  swiftpm,
  fetchSwiftPMDeps,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "cgtcalc";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0.1.0-unstable-2026-11-26";
=======
<<<<<<< HEAD
  version = "0.1.0-unstable-2026-11-26";
=======
  version = "0.1.0-unstable-2026-12-03";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0.1.0-unstable-2026-12-03";
=======
  version = "0.1.0-unstable-2026-11-26";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "mattjgalloway";
    repo = "cgtcalc";
<<<<<<< HEAD
<<<<<<< HEAD
    rev = "274469630b2d0c7e7c875321731c440edf97d97f";
    hash = "sha256-puop8lWi11bPodsDV+kdsss0YTwvJtDvt4yFPoKHNRY=";
=======
<<<<<<< HEAD
    rev = "274469630b2d0c7e7c875321731c440edf97d97f";
    hash = "sha256-puop8lWi11bPodsDV+kdsss0YTwvJtDvt4yFPoKHNRY=";
=======
    rev = "67799a9b666d4050d47a0e3338578579c5c465c1";
    hash = "sha256-uCCd3xFbeabNMZjglJDobNtvcVZ+BFczzPEuVhwLQps=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    rev = "67799a9b666d4050d47a0e3338578579c5c465c1";
    hash = "sha256-uCCd3xFbeabNMZjglJDobNtvcVZ+BFczzPEuVhwLQps=";
=======
    rev = "274469630b2d0c7e7c875321731c440edf97d97f";
    hash = "sha256-puop8lWi11bPodsDV+kdsss0YTwvJtDvt4yFPoKHNRY=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };
  nativeBuildInputs = [
    swift
    swiftpm
  ];

  swiftpmDeps = fetchSwiftPMDeps {
    inherit (finalAttrs) src;
    hash = "sha256-FBoYVbVMdSZ2q89h7Mcn6vlPNScTJqzoSJKS6wgUGwY=";
  };

  installPhase = ''
    runHook preInstall
    mkdir -p $out/bin
    cp $(swiftpmBinPath)/cgtcalc $out/bin/
    runHook postInstall
  '';

  doCheck = !stdenv.hostPlatform.isDarwin;

  passthru.updateScript = nix-update-script {
    extraArgs = [ "--version=branch" ];
  };

  meta = {
    description = "UK capital gains tax calculator written in Swift";
    homepage = "https://github.com/mattjgalloway/cgtcalc";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.dwoffinden ];
    mainProgram = "cgtcalc";
    platforms = lib.platforms.all;
  };
})
