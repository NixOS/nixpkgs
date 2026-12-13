{
  lib,
  replaceVars,
  fetchFromGitHub,
  rustPlatform,
  aws-lc,
  buildNpmPackage,
  openapi-generator-cli,
  nixosTests,
  nix-update-script,
  openssl,
  perl,
  pkg-config,
  sqlite,
  zstd,
  withRDPLegacyTLSBackend ? false,
}:
rustPlatform.buildRustPackage (
  finalAttrs:
  let
    webUi = buildNpmPackage {
      pname = "warpgate-web";
      version = finalAttrs.version;

      src = finalAttrs.src;
      sourceRoot = "${finalAttrs.src.name}/warpgate-web";

      patches = [
        ./web-ui-package-json.patch
      ];

      npmDepsHash = "sha256-e81IWZoxLU437Km3Qzqi7UoEok6T0daaUQk6AmmC7mI=";

      nativeBuildInputs = [ openapi-generator-cli ];

      __structuredAttrs = true;

      preBuild = "rm node_modules/.bin/openapi-generator-cli";

      installPhase = ''
        runHook preInstall
        cp -R dist $out
        runHook postInstall
      '';
    };
  in
  {
    pname = "warpgate";
    version = "0.32.0";

    src = fetchFromGitHub {
      owner = "warp-tech";
      repo = "warpgate";
      tag = "v${finalAttrs.version}";
      hash = "sha256-T4IfRoofoZc8WfeR3xOiJUQ4wiKZqYM3zZEUX2DejrY=";
    };

    cargoHash = "sha256-wP+NJ54PeiALALKaZtJgTY6/AuSOupJYK1zMWuBGdiw=";

    patches = [
      (replaceVars ./hardcode-version.patch { inherit (finalAttrs) version; })
      ./rustc-compat.patch
    ];

    env = {
      # uses nightly feature: gethostname, once_cell_try
      RUSTC_BOOTSTRAP = true;
      RUSTFLAGS = "--cfg tokio_unstable";
      # trim-paths is still unstable in cargo; must be the string "true"
      CARGO_UNSTABLE_TRIM_PATHS = "true";
    };

    nativeBuildInputs = [
      pkg-config
    ]
    ++ lib.optional withRDPLegacyTLSBackend perl;

    buildInputs = [
      aws-lc
      sqlite
      zstd
    ]
    ++ lib.optional withRDPLegacyTLSBackend openssl;

    buildFeatures = [
      "postgres"
      "mysql"
      "sqlite"
    ]
    ++ lib.optional withRDPLegacyTLSBackend "rdp-openssl-tls";

    __structuredAttrs = true;

    preBuild = ''
      rm -rf .cargo/
      ln -rs "${webUi}" warpgate-web/dist
    '';

    # skip check, project included tests require python stuff and docker
    doCheck = false;

    passthru = {
      inherit webUi;
      tests = {
        inherit (nixosTests) warpgate;
      };
      updateScript = nix-update-script {
        extraArgs = [ "--subpackage=webUi" ];
      };
    };

    meta = {
      description = "Smart SSH, HTTPS, MySQL and Postgres bastion that requires no additional client-side software";
      homepage = "https://warpgate.null.page";
      changelog = "https://github.com/warp-tech/warpgate/releases/tag/v${finalAttrs.version}";
      license = lib.licenses.asl20;
      platforms = lib.platforms.linux ++ lib.platforms.darwin;
      mainProgram = "warpgate";
      maintainers = with lib.maintainers; [ alemonmk ];
    };
  }
)
