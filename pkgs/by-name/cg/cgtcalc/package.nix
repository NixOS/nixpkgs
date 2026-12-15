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
  version = "0.1.0-unstable-2026-12-03";

  src = fetchFromGitHub {
    owner = "mattjgalloway";
    repo = "cgtcalc";
    rev = "67799a9b666d4050d47a0e3338578579c5c465c1";
    hash = "sha256-uCCd3xFbeabNMZjglJDobNtvcVZ+BFczzPEuVhwLQps=";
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
