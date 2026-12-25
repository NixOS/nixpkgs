{
  lib,
  fetchFromGitHub,
  buildGoModule,
  stdenvNoCC,
  nodejs,
  pnpm_12,
  fetchPnpmDeps,
  pnpmConfigHook,
  pnpmBuildHook,
  nixosTests,
  nix-update-script,
  versionCheckHook,
}:
buildGoModule (finalAttrs: {
  pname = "pocket-id";
  version = "3.3.0";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "pocket-id";
    repo = "pocket-id";
    tag = "v${finalAttrs.version}";
    hash = "sha256-MnPGHA2r0hifMYyAj2LlxpD7sQFH0qXLlYfhSDROr+g=";
  };

  sourceRoot = "${finalAttrs.src.name}/backend";

  vendorHash = "sha256-MfydEzjaIE3rJqMdesSoHb8lxBrSeHndI+Jt+mf4+xg=";

  subPackages = [ "cmd" ];

  env.CGO_ENABLED = 0;
  ldflags = [
    "-X github.com/pocket-id/pocket-id/backend/internal/version.Current=${finalAttrs.version}"
    "-buildid=${finalAttrs.version}"
  ];

  preBuild = ''
    cp -r ${finalAttrs.frontend}/lib/pocket-id-frontend/dist frontend/dist
  '';

  preCheck = ''
    unset subPackages
  '';

  checkFlags = [
    "-tags=unit"
  ];

  # many tests time out on darwin when waiting for 127.0.0.1 with only `__darwinAllowLocalNetworking = true`
  # caused by `quic.DialAddr` of `quic-go`, works after loosening the sandbox
  __darwinAllowLocalNetworking = finalAttrs.finalPackage.doCheck;
  sandboxProfile = lib.optionalString stdenvNoCC.hostPlatform.isDarwin ''
    (allow network* (remote ip "*:*"))
  '';

  preFixup = ''
    mv $out/bin/cmd $out/bin/pocket-id
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;
  versionCheckProgramArg = "version";

  frontend = stdenvNoCC.mkDerivation {
    pname = "pocket-id-frontend";
    inherit (finalAttrs) version src;

    nativeBuildInputs = [
      nodejs
      pnpmConfigHook
      pnpmBuildHook
      pnpm_12
    ];
    pnpmDeps = fetchPnpmDeps {
      inherit (finalAttrs) pname version src;
      pnpm = pnpm_12;
      fetcherVersion = 5;
      hash = "sha256-zfqQ2ZG5qeV6i61FNauwB5k+4OdTkmxm13lPDv256k8=";
    };

    env.BUILD_OUTPUT_PATH = "dist";

    pnpmWorkspaces = [ "pocket-id-frontend" ];

    installPhase = ''
      runHook preInstall

      mkdir -p $out/lib/pocket-id-frontend
      cp -r frontend/dist $out/lib/pocket-id-frontend/dist

      runHook postInstall
    '';
  };

  passthru = {
    tests = {
      inherit (nixosTests) pocket-id;
    };
    updateScript = nix-update-script {
      extraArgs = [
        "--subpackage"
        "frontend"
      ];
    };
  };

  meta = {
    description = "OIDC provider with passkeys support";
    homepage = "https://pocket-id.org";
    changelog = "https://github.com/pocket-id/pocket-id/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.bsd2;
    mainProgram = "pocket-id";
    maintainers = with lib.maintainers; [
      gepbird
      marcusramberg
      AAAAAASomeThingsFailToEvaluate
      ymstnt
      esch
    ];
    platforms = lib.platforms.unix;
    identifiers.cpeParts = lib.meta.cpeFullVersionWithVendor "pocket-id" finalAttrs.version // {
      # Vendor is pocket-id while product is pocket_id, deviating from pname.
      product = "pocket_id";
    };
  };
})
