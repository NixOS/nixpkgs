{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  nodejs_24,
  buildPackages,
  testers,
  snyk,
}:

buildNpmPackage (finalAttrs: {
  __structuredAttrs = true;

  pname = "snyk";
  version = "1.1309.1";

  src = fetchFromGitHub {
    owner = "snyk";
    repo = "cli";
    tag = "v${finalAttrs.version}";
    hash = "sha256-sWjTxATKNI30h4vbHOZ/aCaOaFxmmYG2tup9hMfqG/s=";

    # TODO: Remove once https://github.com/snyk/cli/pull/6924 is released.
    postFetch = ''
      ${lib.getExe buildPackages.npm-lockfile-fix} $out/package-lock.json
    '';
  };

  npmDepsFetcherVersion = 2;

  npmDepsHash = "sha256-zTbYT/Xki/q7I4R1mFFd7O3HKc7N/vUdb2SR1LntHnE=";

  nodejs = nodejs_24;

  postPatch = ''
    substituteInPlace package.json \
      --replace-fail '"version": "1.0.0-monorepo"' '"version": "${finalAttrs.version}"'
  '';

  postInstall = ''
    # Remove dangling symlinks created during installation (remove -delete to just see the files, or -print '%l\n' to see the target
    find -L $out -type l -print -delete
  '';

  npmBuildScript = "build:prod";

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
