{
  lib,
  fetchFromGitHub,
  maven,
  nix-update-script,
}:
maven.buildMavenPackage (finalAttrs: {
  pname = "keycloak-events";
  version = "0.71";

  src = fetchFromGitHub {
    owner = "p2-inc";
    repo = "keycloak-events";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Z0h+DN/v0PPYzGghge03UWuyfaoIbNVsmcKLHkQQPXw=";
  };

  mvnHash = "sha256-4ONO8TfCwvrV+44Op8rXhnXqQFJoioVJlK/06D3ry8U=";

  mvnParameters = toString [
    # no .git in src
    "-Dmaven.buildNumber.revisionOnScmFailure=v${finalAttrs.version}"
    "-Dspotless.check.skip=true"
    # these start a Keycloak testcontainer
    "-Dtest='!io/phasetwo/keycloak/resources/**,!MdcLoggerEventStoreProviderTest,!WebhookSenderEventListenerProviderTest'"
  ];

  strictDeps = true;
  __structuredAttrs = true;

  installPhase = ''
    runHook preInstall
    install -Dm644 -t "$out" target/keycloak-events-${finalAttrs.version}.jar
    runHook postInstall
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    homepage = "https://github.com/p2-inc/keycloak-events";
    changelog = "https://github.com/p2-inc/keycloak-events/releases/tag/${finalAttrs.src.tag}";
    description = "Keycloak event listener implementations and utilities";
    license = lib.licenses.elastic20;
    maintainers = with lib.maintainers; [ anish ];
  };
})
