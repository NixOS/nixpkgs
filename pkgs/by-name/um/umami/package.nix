{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  fetchpatch2,
  fetchurl,
  inter,
  makeWrapper,
  nixosTests,
  nodejs,
  fetchPnpmDeps,
  pnpmConfigHook,
  pnpm_11,
  pnpm_12,
  prisma_7,
  prisma-engines_7,
  openssl,
  rustPlatform,
  # build variables
  collectApiEndpoint ? "",
  trackerScriptNames ? [ ],
  basePath ? "",
}:
let
  pnpm = pnpm_12;

  sources = lib.importJSON ./sources.json;

  geocities = stdenvNoCC.mkDerivation {
    pname = "umami-geocities";
    version = sources.geocities.date;
    src = fetchurl {
      url = "https://raw.githubusercontent.com/GitSquared/node-geolite2-redist/${sources.geocities.rev}/redist/GeoLite2-City.tar.gz";
      inherit (sources.geocities) hash;
    };

    doBuild = false;

    installPhase = ''
      mkdir -p $out
      cp ./GeoLite2-City.mmdb $out/GeoLite2-City.mmdb
    '';

    meta.license = lib.licenses.cc-by-40;
  };

  # Pin the specific version of prisma to the one used by upstream
  # to guarantee compatibility.
  prisma-engines' = prisma-engines_7.overrideAttrs (
    finalAttrs: prevAttrs: {
      version = "7.10.0";
      src = fetchFromGitHub {
        owner = "prisma";
        repo = "prisma-engines";
        tag = finalAttrs.version;
        hash = "sha256-GRpfrAZrpAgW06v5IaY44JguA1fGyJJ3fxC+pCfg18c=";
      };
      cargoHash = "sha256-zLl2ErsCTXZVShPFLH94GLJ0q2FrMnfnecnfKD7VDL4=";

      cargoDeps = rustPlatform.fetchCargoVendor {
        inherit (prevAttrs) pname;
        inherit (finalAttrs) src version;
        patches = prevAttrs.cargoDeps.vendorStaging.patches or [ ];
        hash = finalAttrs.cargoHash;
      };
    }
  );
  prisma' =
    (prisma_7.override {
      prisma-engines_7 = prisma-engines';
      pnpm_10_latest = pnpm_11;
    }).overrideAttrs
      (
        finalAttrs: prevAttrs: {
          version = "7.10.0";
          src = fetchFromGitHub {
            owner = "prisma";
            repo = "prisma";
            tag = finalAttrs.version;
            hash = "sha256-VOKqrTD18XaCDQ2l5AgND4L8r4OJ3JXJvFgQJ+h1xUw=";
          };
          pnpmDeps = prevAttrs.pnpmDeps.override {
            inherit (finalAttrs) src version;
            fetcherVersion = 4;
            hash = "sha256-mhE2TwouRdtg8XTTFCfx8SwImo3vNd5GVcHg01+Xhl0=";
          };
        }
      );
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "umami";
  version = "3.5.0";

  nativeBuildInputs = [
    makeWrapper
    nodejs
    pnpmConfigHook
    pnpm
  ];

  src = fetchFromGitHub {
    owner = "umami-software";
    repo = "umami";
    tag = "v${finalAttrs.version}";
    hash = "sha256-W3y4o5Jre/3VjhxRD2UJHSaLrBlEji9slhL732MEiOE=";
  };

  patches = [
    # https://github.com/umami-software/umami/security/advisories/GHSA-vhf9-rcmp-v5fc
    # CVE-2026-138445
    (fetchpatch2 {
      name = "CVE-2026-138445.patch";
      url = "https://github.com/umami-software/umami/commit/98937e71bd776a44c58190051a58cdac811a5daf.patch?full_index=1";
      hash = "sha256-+kz+GSmh1uZ2DmAR/cJwxq65EtR0jSdk9eeS8t8Z3uc=";
    })
  ];

  postPatch = ''
    # Umami uses next/font/google, which tries to download from Google Fonts at build time.
    # Replace that code with a copy of the required font(s) from nixpkgs instead.
    substituteInPlace ./src/app/layout.tsx \
      --replace-fail "import { Inter } from 'next/font/google';" "import localFont from 'next/font/local';" \
      --replace-fail 'const inter = Inter({' "const inter = localFont({ src: './Inter.ttf',"

    cp "${inter}/share/fonts/truetype/InterVariable.ttf" src/app/Inter.ttf

    # Biome executable needs to be patched to run, but we don't need to format code anyway, so just skip it.
    # Also, increase test timeout as some tests may take longer on resource-constrained machines.
    substituteInPlace ./package.json \
      --replace-fail ' && biome format --write src/tracker/index.d.ts src/tracker/errors.d.ts src/tracker/error-utils.d.ts"' '"' \
      --replace-fail '"vitest run"' '"vitest run --test-timeout=10000"'
    substituteInPlace ./scripts/generate-api-client.ts \
      --replace-fail 'await format(written);' ""
  '';

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs)
      pname
      version
      src
      ;
    inherit pnpm;
    fetcherVersion = 4;
    hash = "sha256-oVHfFS1LQSnUm2z2STz6IjPnIfwsAjrud85/9w0l08w=";
  };

  env.NODE_ENV = "production";
  env.NEXT_TELEMETRY_DISABLED = "1";

  env.COLLECT_API_ENDPOINT = collectApiEndpoint;
  env.TRACKER_SCRIPT_NAME = lib.concatStringsSep "," trackerScriptNames;
  env.BASE_PATH = basePath;

  # Needs to be non-empty during build
  env.DATABASE_URL = "postgresql://";
  # No DB is available during build
  env.SKIP_DB_CHECK = "1";

  # Geocities is handled manually
  env.SKIP_BUILD_GEO = "1";

  # Allow prisma-cli to find prisma-engines without having to download them
  # Only needed at build time for `prisma generate`.
  env.PRISMA_QUERY_ENGINE_LIBRARY = "${finalAttrs.passthru.prisma-engines}/lib/libquery_engine.node";
  env.PRISMA_SCHEMA_ENGINE_BINARY = "${finalAttrs.passthru.prisma-engines}/bin/schema-engine";

  buildPhase = ''
    runHook preBuild

    pnpm build

    runHook postBuild
  '';

  checkPhase = ''
    runHook preCheck

    # Tests fail if NODE_ENV=production
    # Logging is much more readable when CI=1
    NODE_ENV=development CI=1 pnpm test

    runHook postCheck
  '';

  doCheck = true;

  installPhase = ''
    runHook preInstall

    mv .next/standalone $out
    mv .next/static $out/.next/static

    cp -R public $out/public
    cp -R prisma $out/prisma
    cp prisma.config.ts $out/prisma.config.ts
    substituteInPlace $out/prisma.config.ts \
      --replace-fail "import 'dotenv/config';" "" \
      --replace-fail "from 'prisma/config';" "from '${finalAttrs.passthru.prisma}/lib/prisma/packages/config';"

    mkdir -p $out/bin
    # Run database migrations before starting umami.
    # Add openssl to PATH since it is required for prisma to make SSL connections.
    # Force working directory to $out because umami assumes many paths are relative to it (e.g., prisma and geolite).
    makeWrapper ${nodejs}/bin/node $out/bin/umami-server  \
      --set NODE_ENV production \
      --set NEXT_TELEMETRY_DISABLED 1 \
      --set GEOLITE_DB_PATH ${lib.escapeShellArg "${finalAttrs.passthru.geocities}/GeoLite2-City.mmdb"} \
      --prefix PATH : ${
        lib.makeBinPath [
          openssl
          nodejs
        ]
      } \
      --chdir $out \
      --run "${lib.getExe finalAttrs.passthru.prisma} migrate deploy" \
      --add-flags "$out/server.js"

    runHook postInstall
  '';

  passthru = {
    tests = {
      inherit (nixosTests) umami;
    };
    inherit
      sources
      geocities
      ;
    prisma = prisma';
    prisma-engines = prisma-engines';
    updateScript = ./update.sh;
  };

  meta = {
    changelog = "https://github.com/umami-software/umami/releases/tag/v${finalAttrs.version}";
    description = "Simple, easy to use, self-hosted web analytics solution";
    homepage = "https://umami.is/";
    license = with lib.licenses; [
      mit
      cc-by-40 # geocities
    ];
    platforms = lib.platforms.linux;
    mainProgram = "umami-server";
    maintainers = with lib.maintainers; [ diogotcorreia ];
  };
})
