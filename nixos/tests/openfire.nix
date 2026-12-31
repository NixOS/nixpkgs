{
  lib,
  pkgs,
  ...
}:

{
  name = "openfire";

  meta.teams = with lib.teams; [ ngi ];

  nodes.machine =
    { ... }:
    {
      services.openfire = {
        enable = true;

        # Galene is selected here, and the REST API plugin is installed through the
        # administration console below, to check that the module keeps those.
        plugins = [ pkgs.openfire-galene-plugin ];

        settings = {
          # The REST API plugin only serves its endpoints when its own switch is on.
          plugin.restapi.enabled = "true";
          # And its authentication bypass is honoured by the console only when it accepts
          # the wildcard exclusion that the plugin registers.
          adminConsole.access."allow-wildcards-in-excludes" = "true";
        };
      };

      environment.systemPackages = [ pkgs.curl ];
      # The credentials of the unit, where a deployment keeps them.
      environment.etc."credstore/openfire.admin-password" = {
        text = "admin";
        mode = "0400";
      };
      environment.etc."credstore/openfire.encryption-key" = {
        # Openfire takes the first sixteen bytes of this string as the AES key.
        text = "insecure-default-encryption-key!";
        mode = "0400";
      };
      # The jar that the test installs in the state directory, as the console page would.
      system.extraDependencies = [ pkgs.openfire-rest-api-plugin ];
    };

  testScript = ''
    baseUrl = "http://127.0.0.1:9090"

    processed = "'Finished processing all plugins'"
    # The `admin` plugin is a directory of the package, so it logs its name without a version.
    restapi = "\"Successfully loaded plugin 'restapi-\""

    # The journal keeps the lines of the earlier starts, so a start is told from the next one by
    # counting them: the helpers remember how many they have seen.
    seen = {"starts": 0, "restapi": 0}

    def wait_for_more(pattern, key):
        seen[key] += 1
        machine.wait_until_succeeds(
            "test \"$(journalctl --unit openfire.service --output=cat"
            f" | grep --count --fixed-strings {pattern} || true)\" -ge {seen[key]}",
            timeout=240,
        )

    def wait_for_start():
        wait_for_more(processed, "starts")

    def wait_for_restapi():
        wait_for_more(restapi, "restapi")

    machine.start()
    machine.wait_for_unit("multi-user.target")
    machine.wait_for_unit("openfire.service")

    with subtest("the plugins of the server and of the configuration are processed"):
        wait_for_start()
        # The plugins of the server itself, and the one that the module linked.
        for plugin in ["admin'", "search-", "galene-"]:
            machine.succeed(
                f"journalctl --unit openfire.service | grep -q \"Successfully loaded plugin '{plugin}\""
            )
        # The REST API plugin is not in the configuration, so it is not loaded yet.
        machine.fail(
            "journalctl --unit openfire.service | grep -q \"Successfully loaded plugin 'restapi-\""
        )

    with subtest("the unit is confined"):
        # The exposure level is 1.2; the threshold has to follow the hardening, and to be
        # raised when a check of `systemd-analyze` is added.
        print(machine.succeed("systemd-analyze security openfire.service --threshold=12 --no-pager"))

    with subtest("the administration console serves its login page"):
        machine.wait_until_succeeds(
            f"curl --silent --fail --output /dev/null {baseUrl}/login.jsp",
            timeout=120,
        )
        # A protected page redirects to the login page instead of the setup wizard,
        # which is what tells that the first-time setup ran.
        machine.succeed(
            "curl --silent --output /dev/null --write-out '%{http_code} %{redirect_url}' "
            f"{baseUrl}/index.jsp | grep -q '^302 .*login.jsp'"
        )

    with subtest("the secure administration console serves its login page over TLS"):
        machine.wait_until_succeeds(
            "curl --silent --fail --insecure --output /dev/null https://127.0.0.1:9091/login.jsp",
            timeout=120,
        )

    with subtest("the state directory holds the configuration and the state"):
        stateDirs = machine.succeed("ls -d /var/lib/openfire/*/").split()
        assert len(stateDirs) == 1, stateDirs
        stateDir = stateDirs[0].rstrip("/")
        machine.succeed(f"stat --format=%a {stateDir} | grep -qx 700")
        machine.succeed(f"test -f {stateDir}/conf/openfire.xml")
        # The placeholders were replaced, and the server rewrote the file after the setup.
        machine.fail(f"grep -q '__admin-password__' {stateDir}/conf/openfire.xml")
        machine.fail(f"grep -q '__encryption-key__' {stateDir}/conf/openfire.xml")
        machine.succeed(f"grep -q '<setup>true</setup>' {stateDir}/conf/openfire.xml")
        machine.succeed(f"test -s {stateDir}/resources/security/keystore")
        # The tree of the server is linked, the state files are real, and the jar directory is
        # writable because the server extracts the jars there.
        machine.succeed(f"test -L {stateDir}/lib")
        machine.succeed(f"test ! -L {stateDir}/conf/security.xml")
        machine.succeed(f"test -L {stateDir}/plugins/admin")
        machine.succeed(f"test -L {stateDir}/plugins/galene.jar")
        machine.succeed(f"test ! -L {stateDir}/plugins")
        # The manifest records what the module installed.
        machine.succeed(f"grep -q '^galene.jar$' {stateDir}/.declarative-plugins")
        machine.fail(f"grep -q '^restAPI.jar$' {stateDir}/.declarative-plugins")

    with subtest("a plugin installed through the administration console is loaded"):
        machine.succeed("systemctl stop openfire.service")
        # What the plugin page of the console does: a jar of the server, in `plugins`.
        machine.succeed(
            "install --owner=openfire --group=openfire --mode=600 "
            f"${pkgs.openfire-rest-api-plugin}/opt/plugins/restAPI.jar {stateDir}/plugins/restAPI.jar"
        )
        machine.succeed("systemctl start openfire.service")
        wait_for_start()
        wait_for_restapi()
        # The jar is not one of the links of the module: the server owns it now.
        machine.succeed(f"test ! -L {stateDir}/plugins/restAPI.jar")

    with subtest("the plugin of the console survives a restart of the server"):
        machine.succeed("systemctl restart openfire.service")
        wait_for_start()
        # The module did not install this jar, so the server read it from the state.
        wait_for_restapi()
        machine.succeed(f"test -f {stateDir}/plugins/restAPI.jar")
        machine.succeed(f"test ! -L {stateDir}/plugins/restAPI.jar")
        machine.succeed(f"test -L {stateDir}/plugins/galene.jar")

    with subtest("a plugin of the configuration that is no longer selected is removed"):
        machine.succeed("systemctl stop openfire.service")
        # What the module installed and has to undo: the link, its entry in the manifest, and
        # the extracted directory, from which the server would load the plugin without a jar.
        machine.succeed(f"ln -sfn /dev/null {stateDir}/plugins/stale.jar")
        machine.succeed(f"mkdir --parents {stateDir}/plugins/stale")
        machine.succeed(f"printf '%s\\n' stale.jar >> {stateDir}/.declarative-plugins")
        machine.succeed("systemctl start openfire.service")
        wait_for_start()
        machine.succeed(f"test ! -L {stateDir}/plugins/stale.jar")
        machine.succeed(f"test ! -e {stateDir}/plugins/stale")
        # The plugins that are still selected are left alone.
        machine.succeed(f"test -L {stateDir}/plugins/galene.jar")
        machine.succeed(f"test -f {stateDir}/plugins/restAPI.jar")
        wait_for_restapi()

    with subtest("the state of a version is copied into the next one"):
        machine.succeed("systemctl stop openfire.service")
        # As an upgrade leaves it: the state of a version that is older than the package.
        machine.succeed(f"mv {stateDir} /var/lib/openfire/0.0.0")
        machine.succeed("touch /var/lib/openfire/0.0.0/embedded-db/marker")
        machine.succeed("systemctl start openfire.service")
        machine.wait_until_succeeds(
            "test -e /var/lib/openfire/0.0.0/embedded-db/marker", timeout=60
        )
        machine.wait_until_succeeds(f"test -e {stateDir}/embedded-db/marker", timeout=120)
        machine.succeed(
            "journalctl --unit openfire.service | grep -q 'Copying the state of 0.0.0'"
        )
        wait_for_start()
        # The previous state directory is not modified.
        machine.succeed("test -e /var/lib/openfire/0.0.0/conf/openfire.xml")
        # The jar of the console is state, so it is copied; the links are made again.
        machine.succeed(f"test -f {stateDir}/plugins/restAPI.jar")
        machine.succeed(f"test ! -L {stateDir}/plugins/restAPI.jar")
        wait_for_restapi()
  '';
}
