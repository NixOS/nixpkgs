{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  makeWrapper,
  nix-update-script,
  nixosTests,
  nodejs,
  npm-lockfile-fix,
  openssl,
  prisma-engines_7,
  prisma_7,
}:

buildNpmPackage (finalAttrs: {
  pname = "spliit";
  version = "1.30.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "spliit-app";
    repo = "spliit";
    tag = finalAttrs.version;
    postFetch = "${lib.getExe npm-lockfile-fix} $out/package-lock.json";
    hash = "sha256-qMfP3SpqUAfnAechy4Q0wuNWlgSXaJLDTrMD0go5iQU=";
  };

  npmDepsHash = "sha256-uZuZOvsyUTslwYF1WMZENIxU2Guqe985hXF4b/D1VIM=";

  # Otherwise postinstall will attempt to run DB migrations
  npmFlags = [ "--ignore-scripts" ];

  nativeBuildInputs = [ makeWrapper ];

  env = {
    NEXT_TELEMETRY_DISABLED = 1;
    PRISMA_SCHEMA_ENGINE_BINARY = lib.getExe prisma-engines_7;

    # Must be valid at build time
    POSTGRES_PRISMA_URL = "postgresql://localhost";
    POSTGRES_URL_NON_POOLING = "postgresql://localhost";
  };

  preBuild = ''
    npx prisma generate
  '';

  doCheck = true;

  checkPhase = ''
    runHook preCheck

    npm test

    runHook postCheck
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share
    cp -r .next/standalone $out/share/spliit
    cp -r .next/static $out/share/spliit/.next/static
    cp -r public prisma prisma.config.ts $out/share/spliit

    substituteInPlace $out/share/spliit/prisma.config.ts \
      --replace-fail "from 'prisma/config'" "from '${prisma_7}/lib/prisma/packages/config'"

    # Next.js evaluates next.config.mjs at build time, but the S3 settings are only known at run time.
    substituteInPlace $out/share/spliit/server.js \
      --replace-fail '"remotePatterns":[]' '"remotePatterns":((env) =>
        env.S3_UPLOAD_ENDPOINT
          ? [{ hostname: new URL(env.S3_UPLOAD_ENDPOINT).hostname }]
          : env.S3_UPLOAD_BUCKET && env.S3_UPLOAD_REGION
            ? [{ hostname: `''${env.S3_UPLOAD_BUCKET}.s3.''${env.S3_UPLOAD_REGION}.amazonaws.com` }]
            : []
      )(process.env)'

    rm -r $out/share/spliit/node_modules/@img/*musl*

    # Next.js can only write its cache below the application directory.
    rm -rf $out/share/spliit/.next/cache
    ln -s /var/cache/spliit $out/share/spliit/.next/cache

    makeWrapper ${lib.getExe nodejs} $out/bin/spliit \
      --set NODE_ENV production \
      --set NEXT_TELEMETRY_DISABLED 1 \
      --set CHECKPOINT_DISABLE 1 \
      --prefix PATH : ${lib.makeBinPath [ openssl ]} \
      --chdir $out/share/spliit \
      --run "${lib.getExe prisma_7} migrate deploy" \
      --add-flags $out/share/spliit/server.js

    runHook postInstall
  '';

  passthru = {
    tests = { inherit (nixosTests) spliit; };
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Web application for sharing expenses with friends and family";
    homepage = "https://spliit.app";
    changelog = "https://github.com/spliit-app/spliit/releases/tag/${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ n3tcat ];
    mainProgram = "spliit";
    platforms = lib.platforms.linux;
  };
})
