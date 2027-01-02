{
  buildGoModule,
  fetchFromGitHub,
  lib,
  nix-update-script,
}:
buildGoModule (finalAttrs: {
  pname = "sftpgo-plugin-auth";
  version = "1.0.19";

  src = fetchFromGitHub {
    owner = "sftpgo";
    repo = "sftpgo-plugin-auth";
    tag = "v${finalAttrs.version}";
    hash = "sha256-hOtUBXVo58uOC7vSBU/xP+H63mz4wWAi3+TBnB2JPjA=";
  };

  vendorHash = "sha256-HctQYOgP9h71f9Dcz8nXr+D5Idx9UjeSs3LEBw5zEnA=";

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
