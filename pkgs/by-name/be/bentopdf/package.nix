{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  nix-update-script,
  nixosTests,
  simpleMode ? true,
}:
buildNpmPackage (finalAttrs: {
  pname = "bentopdf";
  version = "2.8.12";

  src = fetchFromGitHub {
    owner = "alam00000";
    repo = "bentopdf";
    tag = "v${finalAttrs.version}";
    hash = "sha256-jHn0m7UByu1OUCJfAhD8oFPEviR/Cfl8ZX/uX1AwIs4=";
  };
  npmDepsHash = "sha256-0CL7Na5aauNbBmqHbwzp4cQw7ZQ4/AoUn5+htylJ8pM=";
  npmDepsFetcherVersion = 2;

  npmBuildFlags = [
    "--"
    "--mode"
    "production"
  ];

  env.SIMPLE_MODE = lib.boolToString simpleMode;

  installPhase = ''
    runHook preInstall

    mkdir -p $out
    cp -r dist/* $out/

    runHook postInstall
  '';

  passthru = {
    tests = {
      inherit (nixosTests.bentopdf) caddy nginx;
    };
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Privacy-first PDF toolkit";
    homepage = "https://bentopdf.com";
    changelog = "https://github.com/alam00000/bentopdf/releases";
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [
      charludo
      stunkymonkey
    ];
  };
})
