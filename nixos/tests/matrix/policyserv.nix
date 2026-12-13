{
  lib,
  ...
}:
{
  name = "policyserv";

  meta.maintainers = with lib.maintainers; [ hexa ];

  containers.machine = {
    services.policyserv = {
      enable = true;
      settings = {
        PS_HOMESERVER_NAME = "policyserv.local";
      };
    };
  };

  testScript =
    { containers, ... }:
    # python
    ''
      machine.wait_for_unit("policyserv.service")
      machine.wait_for_open_port(8080)

      machine.succeed("curl --fail http://${containers.machine.services.policyserv.settings.PS_HTTP_BIND}/.well-known/matrix/policy_server")

      with subtest("Hardening"):
        machine.log(machine.execute("systemd-analyze security policyserv.service | grep -v ✓")[1])
    '';

}
