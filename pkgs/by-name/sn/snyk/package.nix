{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  nodejs_24,
  npm-lockfile-fix,
  testers,
  snyk,
}:

buildNpmPackage (finalAttrs: {
  __structuredAttrs = true;

  pname = "snyk";
  version = "1.1310.0";

  src = fetchFromGitHub {
    owner = "snyk";
    repo = "cli";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ViLCNgugBftLmdxxn7XsGJhpCKnXwVVCVKrl3T5B35Q=";

    # Upstream omits resolved URLs and integrity hashes from the lockfile.
    postFetch = ''
      ${lib.getExe npm-lockfile-fix} $out/package-lock.json
    '';
  };

  npmDepsFetcherVersion = 2;

  npmDepsHash = "sha256-T5jmIzbTB2k3vV3wKQFcB4hkDoCxLglWUzSD9wK3ics=";

  nodejs = nodejs_24;

  postPatch = ''
    substituteInPlace package.json \
      --replace-fail '"version": "1.0.0-monorepo"' '"version": "${finalAttrs.version}"'

    # Keep Node on PATH when npm sources $stdenv/setup to patch tsc's shebang.
    export stdenv _PATH="$PATH"
  '';

  # Run @snyk/cli-interface's prepare script only after npm patches its shebangs.
  npmInstallFlagsArray = [ "--ignore-scripts=false" ];
  # The nested npm ci needs TypeScript even during npm prune.
  env.npmInstallFlags = "--include=dev";

  npmBuildScript = "build:prod";

  postInstall = ''
    # Remove dangling links to local workspaces.
    find "$out/lib/node_modules" -xtype l -delete
  '';

  passthru.tests.version = testers.testVersion {
    package = snyk;
  };

  meta = {
    description = "Scans and monitors projects for security vulnerabilities";
    homepage = "https://snyk.io";
    changelog = "https://github.com/snyk/cli/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ iamanaws ];
    mainProgram = "snyk";
  };
})
