{ pkgs, ... }:
{
  name = "rstudio-server-test";
  meta.maintainers = with pkgs.lib.maintainers; [
    jbedo
  ];

  nodes.machine =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      services.rstudio-server.enable = true;
    };

  nodes.customPackageMachine =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      services.rstudio-server = {
        enable = true;
        package = pkgs.rstudioServerWrapper.override { packages = [ pkgs.rPackages.ggplot2 ]; };
      };
    };

  nodes.customPortMachine = {
    services.rstudio-server = {
      enable = true;
      listenPort = 8888;
    };
  };

  nodes = {
    openFirewallMachine = {
      services.rstudio-server = {
        enable = true;
        listenAddr = "0.0.0.0";
        openFirewall = true;
      };
    };
    client = { };
  };

  testScript = /* python */ ''
    machine.wait_for_unit("rstudio-server.service")
    machine.succeed("curl -f -vvv -s http://127.0.0.1:8787")

    customPackageMachine.wait_for_unit("rstudio-server.service")
    customPackageMachine.succeed("curl -f -vvv -s http://127.0.0.1:8787")

    customPortMachine.wait_for_unit("rstudio-server.service")
    customPortMachine.fail("curl -f -vvv -s http://127.0.0.1:8787")
    customPortMachine.succeed("curl -f -vvv -s http://127.0.0.1:8888")

    openFirewallMachine.wait_for_unit("rstudio-server.service")
    client.systemctl("start network-online.target")
    client.wait_for_unit("network-online.target")
    client.succeed("curl -f -vvv -s openFirewallMachine:8787")
  '';
}
