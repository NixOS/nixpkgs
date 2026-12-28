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
  version = "0.1.0-unstable-2026-12-27";

  src = fetchFromGitHub {
    owner = "mattjgalloway";
    repo = "cgtcalc";
    rev = "a350bffc54124e36655a0aa1d3770317a44d24fe";
    hash = "sha256-EF+xyf93Ywkc99pM067Imch6oLzd5ZR/kN+6MxNCaso=";
  };
  nativeBuildInputs = [
    swift
    swiftpm
  ];

  swiftpmDeps = fetchSwiftPMDeps {
    inherit (finalAttrs) src;
    hash = "sha256-FBoYVbVMdSZ2q89h7Mcn6vlPNScTJqzoSJKS6wgUGwY=";
  };

  postPatch = ''
    substituteInPlace Tests/cgtcalcTests/CLITests.swift \
      --replace-fail '"/bin/sleep"' "\"$(type -P sleep)\""
  '';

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
