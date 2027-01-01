{
  fetchFromGitHub,
  lib,
  mkPlugin,
}:
mkPlugin (finalAttrs: {
  pname = "jellyfin-plugin-ldapauth";
  version = "24";

  src = fetchFromGitHub {
    owner = "jellyfin";
    repo = "jellyfin-plugin-ldapauth";
    tag = "v${finalAttrs.version}";
    hash = "sha256-g1zajkpRxTI/ZaYawDHTwUBwIx3sD71gnQ88iLgCU3I=";
  };

  projectFile = "LDAP-Auth/LDAP-Auth.csproj";
  nugetDeps = ./deps.json;

  meta = {
    description = "Authenticates Jellyfin users against an LDAP database with optional automatic user creation";
    homepage = "https://github.com/jellyfin/jellyfin-plugin-ldapauth";
    changelog = "https://github.com/jellyfin/jellyfin-plugin-ldapauth/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.kybe236 ];
  };
})
