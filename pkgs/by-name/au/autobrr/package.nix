{
  buildGoModule,
  fetchFromGitHub,
  fetchPnpmDeps,
  lib,
  nix-update-script,
  nixosTests,
  nodejs-slim_24,
  pnpmBuildHook,
  pnpmConfigHook,
  pnpm_11_latest,
  stdenvNoCC,
  versionCheckHook,
}:
let
  nodejs-slim = nodejs-slim_24;
  pnpm = pnpm_11_latest.override { inherit nodejs-slim; };
in
buildGoModule (finalAttrs: {
  pname = "autobrr";
  version = "1.94.0";

  src = fetchFromGitHub {
    owner = "autobrr";
    repo = "autobrr";
    tag = "v${finalAttrs.version}";
    hash = "sha256-OUoMdBavMZMFxb70llDF/7lV0kVeRrT6FgzX21Vpl+w=";
  };

  vendorHash = "sha256-3jN6i88qocG07Vh3kApmdxpy0lKtMEmdI2zxcHL4L5Q=";

  excludedPackages = [
    "cmd/autobrr-desktop"
    "test/mockdiscord"
    "test/mockindexer"
  ];

  preBuild = ''
    cp -rT ${finalAttrs.passthru.web} web/dist
  '';

  ldflags = [
    "-s"
    "-X main.version=${finalAttrs.version}"
  ];

  checkFlags = lib.optionals stdenvNoCC.hostPlatform.isDarwin [
    # stats /etc/passwd, which the darwin sandbox denies
    "-skip=^TestIsOwnedByCurrentUser_OtherUser$"
  ];

  __darwinAllowLocalNetworking = true;

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "version";

  passthru = {
    tests = { inherit (nixosTests) autobrr; };
    updateScript = nix-update-script { extraArgs = [ "--subpackage=web" ]; };
    web = stdenvNoCC.mkDerivation (finalAttrs': {
      pname = "${finalAttrs.pname}-web";
      inherit (finalAttrs) version src;

      sourceRoot = "${finalAttrs'.src.name}/web";

      nativeBuildInputs = [
        nodejs-slim
        pnpm
        pnpmBuildHook
        pnpmConfigHook
      ];

      pnpmDeps = fetchPnpmDeps {
        inherit (finalAttrs')
          pname
          version
          src
          sourceRoot
          ;
        inherit pnpm;
        fetcherVersion = 5;
        hash = "sha256-nWeIqNChWgNOcqQx6kKKxTzivhBQKY8ic9fhfrnScFg=";
      };

      installPhase = ''
        runHook preInstall
        cp -r dist "$out"
        runHook postInstall
      '';

      doCheck = true;
      checkPhase = ''
        runHook preCheck
        pnpm test
        runHook postCheck
      '';
    });
  };

  meta = {
    description = "Download automation for torrents and usenet";
    homepage = "https://autobrr.com/";
    changelog = "https://github.com/autobrr/autobrr/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl2Plus;
    sourceProvenance = with lib.sourceTypes; [ fromSource ];
    maintainers = with lib.maintainers; [
      av-gal
      connor-grady
    ];
    mainProgram = "autobrr";
    platforms = with lib.platforms; darwin ++ freebsd ++ linux;
  };
})
