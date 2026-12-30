{ lib, ... }:
let
  oidcPort = 5556;
  oidcIssuer = "http://127.0.0.1:${toString oidcPort}/dex";
  siteUrl = "http://localhost";
  user = {
    username = "user";
    email = "user@example.com";
    password = "password";
  };
in
{
  name = "freshrss-oidc";
  meta.maintainers = with lib.maintainers; [ abanksss ];

  nodes.machine =
    { pkgs, ... }:
    {
      services.freshrss = {
        enable = true;
        baseUrl = siteUrl;
        authType = "oidc";
        defaultUser = user.username;
        oidc = {
          issuer = oidcIssuer;
          clientId = "freshrss";
          clientSecretFile = "/etc/dex/freshrss-secret";
          cryptoPassphraseFile = pkgs.writeText "freshrss-oidc-crypto" "0123456789abcdef0123456789abcdef";
        };
      };

      services.dex = {
        enable = true;
        settings = {
          issuer = oidcIssuer;
          storage.type = "memory";
          web.http = "127.0.0.1:${toString oidcPort}";
          oauth2.skipApprovalScreen = true;
          staticClients = [
            {
              id = "freshrss";
              name = "FreshRSS";
              redirectURIs = [ "${siteUrl}/i/oidc/" ];
              secretFile = "/etc/dex/freshrss-secret";
            }
          ];
          enablePasswordDB = true;
          staticPasswords = [
            {
              inherit (user) email username;
              preferredUsername = user.username;
              # bcrypt hash of the test password "password".
              hash = "$2a$10$2b2cU8CPhOTaGrs1HRQuAueS7JTT5ZHsHSzYiFPm1leZck7Mc8T4W";
              userID = "08a8684b-db88-4b73-90a9-3cd1661f5466";
            }
          ];
        };
      };

      environment.etc."dex/freshrss-secret" = {
        mode = "0444";
        text = "freshrss-secret";
      };

      networking.firewall.allowedTCPPorts = [ 80 ];
    };

  testScript = ''
    import re
    from html import unescape
    from shlex import quote
    from urllib.parse import urljoin

    SITE_URL = "${siteUrl}"
    ISSUER = "${oidcIssuer}"
    USERNAME = "${user.username}"
    EMAIL = "${user.email}"
    PASSWORD = "${user.password}"
    COOKIE_JAR = "/tmp/cookies"

    def curl(url, *flags):
        cmd = ["curl", "--fail-with-body", "-sS", "-b", COOKIE_JAR, "-c", COOKIE_JAR, *flags, url]
        return machine.succeed(" ".join(quote(arg) for arg in cmd))

    def redirect_target(url, *flags):
        target = curl(url, "-o", "/dev/null", "-w", "%{redirect_url}", *flags)
        assert target, f"expected {url} to redirect"
        return target

    start_all()

    with subtest("FreshRSS, Apache httpd, and Dex are running"):
        machine.wait_for_unit("httpd.service")
        machine.wait_for_open_port(80)
        machine.wait_for_unit("dex.service")
        machine.wait_for_open_port(${toString oidcPort})
        machine.wait_until_succeeds(
            f"curl -fsS -o /dev/null {ISSUER}/.well-known/openid-configuration"
        )

    with subtest("An unauthenticated visitor is redirected to Dex"):
        dex_auth_url = redirect_target(f"{SITE_URL}/i/")
        assert dex_auth_url.startswith(ISSUER), f"unexpected OIDC redirect: {dex_auth_url}"

    with subtest("Dex serves the login form"):
        login_form, login_page_url = curl(dex_auth_url, "-L", "-w", "\n%{url_effective}").rsplit("\n", 1)
        match = re.search(r'<form\b[^>]*\baction="([^"]+)"', login_form)
        assert match, "no action found in Dex login form"
        login_url = urljoin(login_page_url, unescape(match.group(1)))

    with subtest("Valid credentials authenticate through OIDC"):
        page = curl(
            login_url,
            "-L",
            "--data-urlencode", f"login={EMAIL}",
            "--data-urlencode", f"password={PASSWORD}",
        )
        assert f"Account: {USERNAME}" in page, "OIDC login did not authenticate the FreshRSS user"

    with subtest("The authenticated session remains usable"):
        page = curl(f"{SITE_URL}/i/")
        assert f"Account: {USERNAME}" in page, "FreshRSS did not retain the authenticated session"
  '';
}
