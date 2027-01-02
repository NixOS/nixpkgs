{
  buildGoModule,
  fetchFromGitHub,
  lib,
  nix-update-script,
}:
buildGoModule (finalAttrs: {
  pname = "sftpgo-plugin-auth";
  version = "1.0.20";

  src = fetchFromGitHub {
    owner = "sftpgo";
    repo = "sftpgo-plugin-auth";
    tag = "v${finalAttrs.version}";
    hash = "sha256-NWlm1u13ItpAsqRep8S3sqB/b3iFcAC9N0SqdoFKIOE=";
  };

  vendorHash = "sha256-bQ9SqAkHNN+3TrAj604PiUDqt2dgoOKLdOd2c1AiFfI=";

  ldflags = [ "-s" ];

  checkFlags =
    let
      # Requires a running glauth server
      skippedTests = [
        "TestAuthFromCache"
        "TestConnectFailover"
        "TestLDAPAuthenticator"
        "TestLDAPMonitor"
        "TestLDAPS"
        "TestMultiAuthenticators"
        "TestMultiAuthenticatorsCache"
        "TestPreserveUserChanges"
        "TestStartTLS"
      ];
    in
    [ "-skip=^${lib.join "$|^" skippedTests}$" ];

  passthru.updateScript = nix-update-script { };

  meta = {
    homepage = "https://github.com/sftpgo/sftpgo-plugin-auth";
    changelog = "https://github.com/sftpgo/sftpgo-plugin-auth/releases/tag/${finalAttrs.src.tag}";
    description = "LDAP/Active Directory authentication for SFTPGo";
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [ connor-grady ];
    mainProgram = "sftpgo-plugin-auth";
  };
})
