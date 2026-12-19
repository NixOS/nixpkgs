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
  # Upstream publishes a release for every build of main, tagged with the short commit hash.
  version = "1.0.0-530981b";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "JellyStat";
    repo = "Jellystat-UI";
    tag = "jellystat-ui-v${finalAttrs.version}";
    hash = "sha256-bdPKn5XeusURxtxKU9rYMcvES1eOll5uc4csbLVXVwk=";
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
    touch $out/${lib.last (lib.splitString "-" finalAttrs.version)}.emtag

    runHook postInstall
  '';

  passthru = {
    updateScript = nix-update-script {
      extraArgs = [ "--version-regex=jellystat-ui-v(.*)" ];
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
