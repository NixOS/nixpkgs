{ lib, ... }:
{
  name = "snips-sh";

  nodes.machine = {
    services.snips-sh = {
      enable = true;
      settings = {
        SNIPS_HTTP_INTERNAL = "http://0.0.0.0:8080";
        SNIPS_SSH_INTERNAL = "ssh://0.0.0.0:2222";
      };
    };
  };

  testScript = ''
    start_all()

    machine.wait_for_unit("snips-sh.service")
    machine.wait_for_open_port(8080)
    machine.succeed("curl --fail http://localhost:8080")

    with subtest("SSH host key survives a reboot"):
        host_key_hash = machine.succeed("sha256sum /var/lib/snips-sh/data/keys/snips")
        machine.shutdown()
        machine.start()
        machine.wait_for_unit("snips-sh.service")
        machine.wait_for_open_port(8080)
        t.assertEqual(host_key_hash, machine.succeed("sha256sum /var/lib/snips-sh/data/keys/snips"))
  '';

  meta.maintainers = with lib.maintainers; [
    isabelroses
    NotAShelf
  ];
}
