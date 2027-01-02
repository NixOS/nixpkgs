{
  fetchFromGitHub,
  buildGo127Module,
  stdenvNoCC,
  nix-update-script,
  nodejs,
  lib,
  fetchPnpmDeps,
  pnpmConfigHook,
  pnpm_11,
}:
let
  pnpm = pnpm_11;
in
buildGo127Module (finalAttrs: {
  pname = "memos";
  version = "26.11.3";
  src = fetchFromGitHub {
    owner = "usememos";
    repo = "memos";
    rev = finalAttrs.version;
    hash = "sha256-HuBKWmXUPxYSDoqb/o8d2FJxv1JkuvWHG9/CEW3rw00=";
  };

  memos-web = stdenvNoCC.mkDerivation (finalWebAttrs: {
    pname = "memos-web";
    inherit (finalAttrs) version src;
    pnpmDeps = fetchPnpmDeps {
      inherit (finalWebAttrs) pname version src;
      inherit pnpm;
      sourceRoot = "${finalWebAttrs.src.name}/web";
      fetcherVersion = 4;
      hash = "sha256-O/eSTfkCln6DZdVnN4b9wnTxsEI840ps1gdbkkEWh3Y=";
    };
    pnpmRoot = "web";
    nativeBuildInputs = [
      nodejs
      pnpmConfigHook
      pnpm
    ];
    buildPhase = ''
      runHook preBuild
      pnpm -C web build
      runHook postBuild
    '';
    installPhase = ''
      runHook preInstall
      cp -r web/dist $out
      runHook postInstall
    '';
  });

  vendorHash = "sha256-YAB0wH4fDdHUIfhUdJ7A5becxLNYBwolOHi+uyWtPlE=";

  ldflags = [
    "-X github.com/usememos/memos/internal/version.Version=${finalAttrs.version}"
  ];

  preBuild = ''
    rm -rf server/frontend/dist
    cp -r ${finalAttrs.memos-web} server/frontend/dist
  '';

  skippedTests = [
    "TestEntrypointDoesNotLoopWhenTargetUIDIsRoot" # requires root
    "TestUserWebhookSigningSecretLifecycle" # requires internet access for example.com
    "TestDevelopmentVersion" # git commit release tests (not usefull)
    "TestPreviousReleaseImage" # git tag checks various versions (not usefull)
  ];

  checkFlags = [ "-skip=^${builtins.concatStringsSep "$|^" finalAttrs.skippedTests}$" ];

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--subpackage"
      "memos-web"
    ];
  };

  meta = {
    homepage = "https://usememos.com";
    description = "Lightweight, self-hosted memo hub";
    changelog = "https://github.com/usememos/memos/releases/tag/${finalAttrs.src.rev}";
    maintainers = with lib.maintainers; [
      indexyz
      kuflierl
    ];
    license = lib.licenses.mit;
    mainProgram = "memos";
  };
})
