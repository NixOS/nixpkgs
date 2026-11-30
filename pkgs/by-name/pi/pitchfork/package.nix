{
  lib,
  fetchFromGitHub,
  fetchPnpmDeps,
  nix-update-script,
  nodejs,
  pnpm_10,
  pnpmConfigHook,
  pkg-config,
  rustPlatform,
  sqlite,
  stdenv,
  versionCheckHook,
}:

let
  pnpm = pnpm_10;
in
rustPlatform.buildRustPackage (
  finalAttrs:
  let
    webui = stdenv.mkDerivation {
      pname = "${finalAttrs.pname}-webui";
      inherit (finalAttrs) version src;

      sourceRoot = "${finalAttrs.src.name}/ui";
      pnpmDeps = finalAttrs.pnpmDeps;

      nativeBuildInputs = [
        nodejs
        pnpm
        pnpmConfigHook
      ];

      buildPhase = ''
        runHook preBuild

        pnpm build

        runHook postBuild
      '';

      installPhase = ''
        runHook preInstall

        mkdir -p $out
        cp -r dist/. $out/

        runHook postInstall
      '';
    };
  in
  {
    pname = "pitchfork";
    version = "2.37.0";

    __structuredAttrs = true;

    src = fetchFromGitHub {
      owner = "jdx";
      repo = "pitchfork";
      tag = "v${finalAttrs.version}";
      hash = "sha256-KQkmvjn1grp2ifopRLPHy3IEn+YFRmht85F7qXHr0FQ=";
    };

    cargoHash = "sha256-8jhWJZGNLONe7SJYDOKX3uT49ijhHKYxbbGlujmbDIQ=";

    cargoDeps = rustPlatform.fetchCargoVendor {
      inherit (finalAttrs) pname src version;
      hash = finalAttrs.cargoHash;
    };

    pnpmDeps = fetchPnpmDeps {
      inherit (finalAttrs) pname version src;
      inherit pnpm;
      sourceRoot = "${finalAttrs.src.name}/ui";
      fetcherVersion = 3;
      hash = "sha256-buX2j8eOyVsElpTUjOyS52KUsI8Iu8OWbqgd79JcwqM=";
    };

    nativeBuildInputs = [ pkg-config ];
    buildInputs = [ sqlite ];

    preBuild = ''
      mkdir -p ui/dist
      cp -r ${webui}/. ui/dist/
    '';

    doCheck = false;

    doInstallCheck = true;
    nativeInstallCheckInputs = [ versionCheckHook ];

    passthru.updateScript = nix-update-script { };

    meta = {
      homepage = "https://pitchfork.jdx.dev";
      description = "Daemons with DX";
      changelog = "https://github.com/jdx/pitchfork/blob/${finalAttrs.src.tag}/CHANGELOG.md";
      license = lib.licenses.mit;
      mainProgram = "pitchfork";
      maintainers = with lib.maintainers; [
        esteve
        anish
      ];
    };
  }
)
