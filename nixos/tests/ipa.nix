{ lib, pkgs, ... }:
let
  domain = "example.com";
  realm = "EXAMPLE.COM";
  server = "ipa.example.com";
  basedn = "dc=example,dc=com";

  caCert =
    pkgs.runCommand "ipa-ca.crt"
      {
        nativeBuildInputs = [ pkgs.openssl ];
      }
      ''
        openssl req -x509 -newkey rsa:2048 -nodes \
          -keyout key.pem -out "$out" -days 365 \
          -subj "/O=${realm}/CN=Certificate Authority"
      '';
in
{
  name = "ipa";

  meta.maintainers = with lib.maintainers; [
    s1341
    benley
  ];

  nodes.machine =
    { pkgs, ... }:
    {
      networking.hostName = "client";
      networking.domain = domain;

      security.ipa = {
        enable = true;
        certificate = caCert;
        inherit
          domain
          realm
          server
          basedn
          ;
      };

      environment.systemPackages = [
        pkgs.nss.tools
      ];
    };

  testScript = ''
    machine.start()
    machine.wait_for_unit("multi-user.target")

    # On first boot without /etc/krb5.keytab, ipa-activation copies the CA cert
    # and intentionally fails with instructions to join the domain.
    machine.succeed("test -f /etc/ipa/ca.crt")
    machine.fail("systemctl is-active ipa-activation.service")

    # Verify generated configuration files and NSS DB
    machine.succeed("grep -q 'realm=${realm}' /etc/ipa/default.conf")
    machine.succeed("grep -q 'default_realm = ${realm}' /etc/krb5.conf")
    machine.succeed("grep -q 'URI ldaps://${server}' /etc/ldap.conf")
    machine.succeed("grep -q 'AuthServerWhitelist' /etc/chromium/policies/managed/freeipa.json")
    machine.succeed("certutil -L -d /etc/ipa/nssdb | grep -q '${realm} IPA CA'")

    # Verify tmpfiles shell symlinks
    machine.succeed("test -x /bin/bash")
    machine.succeed("test -x /bin/zsh")

    # Verify FreeIPA client CLI tools and Python runtime
    machine.succeed("ipa --help >/dev/null")
    machine.succeed("ipa-join --help >/dev/null")
    machine.succeed("ipa-getkeytab --help >/dev/null")

    # Once /etc/krb5.keytab is present, ipa-activation succeeds
    machine.succeed(
        "printf 'addent -password -p host/client.${domain}@${realm} -k 1 -e aes256-cts-hmac-sha1-96\\nsecret\\nwkt /etc/krb5.keytab\\nquit\\n' | ktutil"
    )
    machine.succeed("systemctl restart ipa-activation.service")
    machine.succeed("systemctl is-active ipa-activation.service")
  '';
}
