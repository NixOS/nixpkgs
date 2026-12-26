{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  nodejs_24,
  nix-update-script,
  nixosTests,
}:
buildNpmPackage (finalAttrs: {
  pname = "jellystat-ui";
  # Upstream has no versioned releases, only a build of every commit to main.
  version = "0-unstable-2026-12-19";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "JellyStat";
    repo = "Jellystat-UI";
    rev = "93819d25d4818826d4dd5f22de95ea24a9531f9b";
    hash = "sha256-/cA/vM7HVSTnza/9KfvLrI8WyUWRI3bZip4re7mde7M=";
  };

  nodejs = nodejs_24;

  npmDepsFetcherVersion = 2;
  npmDepsHash = "sha256-jYobTs3mN5knj0Fwikp9AqBhy+4HCHazPAmQJ9vsHV0=";

  makeCacheWritable = true;

  env.NEXT_TELEMETRY_DISABLED = "1";

  installPhase = ''
    runHook preInstall

    cp -r out $out
    # The API reports the running UI build from the name of this marker file,
    # as upstream's release zips do.
    touch $out/${builtins.substring 0 7 finalAttrs.src.rev}.emtag

    runHook postInstall
  '';

  passthru = {
    updateScript = nix-update-script {
      extraArgs = [
        "--version=branch"
        "--version-regex=(0-unstable-.*)"
      ];
    };
    # The UI tracks upstream's main branch, so check it still works with the
    # packaged API.
    tests = { inherit (nixosTests) jellystat; };
  };

  meta = {
    description = "Web interface for Jellystat";
    homepage = "https://github.com/JellyStat/Jellystat-UI";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ mistyttm ];
    platforms = lib.platforms.all;
  };
})
