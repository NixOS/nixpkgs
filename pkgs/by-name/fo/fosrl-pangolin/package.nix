{
  lib,
  fetchFromGitHub,
  esbuild,
  buildNpmPackage,
  makeWrapper,
  formats,
  databaseType ? "sqlite",
  edition ? "oss",
  environmentVariables ? { },
  nixosTests,
  nodejs_24,
  nix-update-script,
}:

assert lib.assertOneOf "databaseType" databaseType [
  "sqlite"
  "pg"
];

assert lib.assertOneOf "edition" edition [
  "enterprise"
  "oss"
  "saas"
];

let
  db =
    isLong:
    if (databaseType == "sqlite") then
      "sqlite"
    else if isLong then
      "postgresql"
    else
      "pg";
in

buildNpmPackage (finalAttrs: {
  pname = "pangolin";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1.28.3";
=======
<<<<<<< HEAD
  version = "1.28.3";
=======
  version = "1.28.2";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.28.2";
=======
  version = "1.28.3";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  __structuredAttrs = true;
  enableParallelBuilding = true;

  src = fetchFromGitHub {
    owner = "fosrl";
    repo = "pangolin";
    tag = finalAttrs.version;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-27THDPIXM0wryoZPDtxYxjakDE5JpSWeXHWYqYPHH4c=";
=======
<<<<<<< HEAD
    hash = "sha256-27THDPIXM0wryoZPDtxYxjakDE5JpSWeXHWYqYPHH4c=";
=======
    hash = "sha256-7kTZuG0gH0LEh+cWk59WjpmDQvn8BG+HXaI/mIG9Q38=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-7kTZuG0gH0LEh+cWk59WjpmDQvn8BG+HXaI/mIG9Q38=";
=======
    hash = "sha256-27THDPIXM0wryoZPDtxYxjakDE5JpSWeXHWYqYPHH4c=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  nodejs = nodejs_24;
  npmDepsFetcherVersion = 2;
  npmDepsHash = "sha256-BDHkiXmObCZ/b70+KyhAbY/k6sz5IUllXhIJ/wD+ci0=";
  npmFlags = [ "--legacy-peer-deps" ];

  nativeBuildInputs = [
    esbuild
    makeWrapper
  ];

  # remove the proprietary code
  postUnpack = lib.optionalString (edition == "oss") ''
    rm -rf server/private
  '';

  # upstream inconsistently updates this
  # so leaving this here in case it's needed
  # postPatch = ''
  #   substituteInPlace server/lib/consts.ts --replace-fail \
  #     'export const APP_VERSION = "${lib.versions.majorMinor finalAttrs.version + ".0"}";' \
  #     'export const APP_VERSION = "${finalAttrs.version}";'
  # '';

  preBuild = ''
    npm run set:${db false}
    npm run set:${edition}
    npm run db:generate
  '';

  buildPhase = ''
    runHook preBuild

    npm run build
    npm run build:cli

    runHook postBuild
  '';

  preInstall = "mkdir -p $out/{bin,share/pangolin}";

  installPhase = ''
    runHook preInstall

    cp -r node_modules $out/share/pangolin/node_modules
    cp -r .next/standalone/. $out/share/pangolin
    cp -r .next/static $out/share/pangolin/.next/static
    cp -r dist $out/share/pangolin/dist
    cp -r server/migrations $out/share/pangolin/dist/init
    cp package.json $out/share/pangolin/package.json

    cp server/db/names.json $out/share/pangolin/dist/names.json
    cp server/db/ios_models.json $out/share/pangolin/dist/ios_models.json
    cp server/db/mac_models.json $out/share/pangolin/dist/mac_models.json

    cp -r public $out/share/pangolin/public

    runHook postInstall
  '';

  preFixup =
    let
      defaultConfig = (formats.yaml { }).generate "pangolin-default-config" {
        app.dashboard_url = "https://pangolin.example.test";
        domains.domain1.base_domain = "example.test";
        gerbil.base_endpoint = "pangolin.example.test";
        server.secret = "A secret string used for encrypting sensitive data. Must be at least 8 characters long.";
      };
      variablesMapped =
        isServer:
        (lib.concatMapAttrsStringSep " " (name: value: "--set ${name} ${value}") (
          {
            NODE_OPTIONS = "enable-source-maps";
            NODE_ENV = "development";
            ENVIRONMENT = "prod";
          }
          // environmentVariables
        ))
        # If we're running Pangolin, test if we have a .nix_skip_setup file in the public
        # and .next directories. If we don't, clean them up and re-create them.
        + lib.optionalString isServer " --run '${
           (lib.concatMapStringsSep " && "
             (
               dir:
               "test -f ${dir}/.nix_skip_setup || { rm -${lib.optionalString (dir == ".next") "r"}f ${dir} && ${
                 if (dir == ".next") then "cp -rd" else "ln -s"
               } ${placeholder "out"}/share/pangolin/${dir} .${
                 lib.optionalString (dir == ".next") " && chmod -R u+w ${dir}"
               }; }"
             )
             [
               ".next"
               "public"
               "node_modules"
             ]
           )
           # Also deploy a small config (if none exists) and run the
           # database migrations before running the server.
         } && test -f config/config.yml || { install -Dm600 ${defaultConfig} config/config.yml && { test -z $EDITOR && { echo \"Please edit $(pwd)/config/config.yml\" and run the server again. && exit 255; } || $EDITOR config/config.yml; }; } && command ${placeholder "out"}/bin/migrate-pangolin-database'";
    in
    lib.concatMapStrings
      (
        attr:
        "makeWrapper $out/share/pangolin/dist/${attr.mjs}.mjs $out/bin/${attr.command} ${
          variablesMapped (attr.mjs == "server")
        }\n"
      )
      [
        {
          mjs = "cli";
          command = "pangctl";
        }
        {
          mjs = "migrations";
          command = "migrate-pangolin-database";
        }
        {
          mjs = "server";
          command = "pangolin";
        }
      ];

  passthru = {
    inherit databaseType;
    tests = { inherit (nixosTests) pangolin; };
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Tunneled reverse proxy server with identity and access control";
    homepage = "https://github.com/fosrl/pangolin";
    changelog = "https://github.com/fosrl/pangolin/releases/tag/${finalAttrs.version}";
    license = [ lib.licenses.agpl3Only ] ++ lib.optional (edition != "oss") lib.licenses.unfree;
    maintainers = with lib.maintainers; [
      jackr
      water-sucks
    ];
    platforms = lib.platforms.linux;
    mainProgram = "pangolin";
  };
})
