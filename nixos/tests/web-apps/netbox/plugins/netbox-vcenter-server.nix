{ pkgs, lib, ... }:

let
  plugin = pkgs.netboxPlugins.netbox-vcenter-server;
  pluginName = "netbox_vcenter";
  pluginUrl = "/plugins/vcenter/";
  pluginPageText = "vcenter.example.test";

  netboxSession = ''
    import json
    import re
    import shlex

    COOKIES = "/tmp/netbox-cookies"
    ADMIN = {"username": "netbox", "password": "netbox", "email": "netbox@example.com"}


    def create_superuser():
        machine.succeed(
            f"DJANGO_SUPERUSER_PASSWORD={ADMIN['password']} "
            f"netbox-manage createsuperuser --noinput --username {ADMIN['username']} --email {ADMIN['email']}"
        )


    def login():
        # The login form is CSRF protected: fetch it (and its cookie), then post it back
        form = machine.succeed(f"curl -sSfL -c {COOKIES} http://localhost/login/")
        csrf = re.search(r'name="csrfmiddlewaretoken" value="([^"]+)"', form)
        t.assertIsNotNone(csrf, "The login page has no CSRF token")
        status = machine.succeed(
            f"curl -sS -b {COOKIES} -c {COOKIES} -e http://localhost/login/ "
            f"--data-urlencode csrfmiddlewaretoken={csrf[1]} "
            f"--data-urlencode username={ADMIN['username']} "
            f"--data-urlencode password={ADMIN['password']} "
            "-o /dev/null -w '%{http_code}' http://localhost/login/"
        )
        t.assertEqual(status, "302", "Login was rejected")


    def get(uri: str):
        return json.loads(
            machine.succeed(
                f"curl -sSfL -b {COOKIES} -H 'Accept: application/json' 'http://localhost/api{uri}'"
            )
        )


    def page_contains(uri: str, text: str):
        machine.succeed(f"curl -sSfL -b {COOKIES} http://localhost{uri} | grep -F -e {shlex.quote(text)}")
  '';
in
{
  name = "netbox-vcenter-server";

  meta.maintainers = with lib.maintainers; [ _1000101 ];

  skipTypeCheck = true;

  interactive.sshBackdoor.enable = true;

  containers.machine.services.netbox = {
    enable = true;
    plugins = _: [ plugin ];
    settings = {
      PLUGINS = [ pluginName ];
      PLUGINS_CONFIG.${pluginName} = {
        vcenter_servers = [ pluginPageText ];
        timeout = 5;
        verify_ssl = true;
      };
    };
    nginx = {
      enable = true;
      hostname = "localhost";
    };
  };

  testScript = ''
    ${netboxSession}

    start_all()
    machine.wait_for_unit("netbox.target")
    machine.wait_until_succeeds("journalctl --since -1m --unit netbox --grep Listening")

    with subtest("Home screen loads"):
        machine.succeed("curl -sSfL http://localhost | grep '<title>Home | NetBox</title>'")

    with subtest("Superuser can be created"):
        create_superuser()

    with subtest("Can login"):
        login()

    with subtest("Plugin is installed"):
        t.assertIn("${pluginName}", get("/status/")["plugins"])

    with subtest("Plugin page renders"):
        page_contains("${pluginUrl}", ${builtins.toJSON pluginPageText})
  '';
}
