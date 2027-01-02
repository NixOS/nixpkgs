{
  lib,
  ...
}:

{
  name = "pcsclite";
  meta.maintainers = [ lib.maintainers.bjornfor ];

  nodes = {
    machine =
      { pkgs, ... }:
      {
        environment.systemPackages = [
          pkgs.pcsc-tools
        ];
        services.pcscd = {
          enable = true;
        };
        # A reader declared in /etc/reader.conf.d (services.pcscd.readerConfigs).
        services.vsmartcard-vpcd.enable = true;
      };
  };

  testScript = ''
    machine.wait_for_unit("pcscd.socket")

    with subtest("client can connect"):
        machine.succeed("pcsc_scan -r")

    with subtest("readers from readerConfigs are loaded"):
        machine.wait_until_succeeds("pcsc_scan -r | grep 'Virtual PCD'", timeout=30)
  '';
}
