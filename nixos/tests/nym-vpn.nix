{ pkgs, ... }:
{
  name = "nym-vpn";
  meta.maintainers = pkgs.nym-vpnd.meta.maintainers;

  nodes.machine = {
    services.nym-vpn.enable = true;

    users.users.alice = {
      isNormalUser = true;
      extraGroups = [ "nym-vpn" ];
    };
    users.users.mallory.isNormalUser = true;
  };

  testScript = ''
    machine.wait_for_unit("nym-vpnd.service")
    machine.wait_for_file("/run/nym-vpn.sock")

    with subtest("polkit knows the action of the daemon"):
        machine.succeed("pkaction --action-id com.nymvpn.vpnd.unix-access")

    with subtest("members of the nym-vpn group can control the daemon"):
        machine.succeed("su - alice -c 'nym-vpnc status'")

    with subtest("other users need to authenticate"):
        machine.fail("su - mallory -c 'timeout 20 nym-vpnc status'")

    with subtest("nym-exclude is a setuid wrapper"):
        machine.succeed("test -u /run/wrappers/bin/nym-exclude")
  '';
}
