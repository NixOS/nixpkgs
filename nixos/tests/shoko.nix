{ runTest }:

{
  default = runTest (
    { lib, ... }:

    {
      name = "Shoko";

      nodes.machine = {
        services.shoko.enable = true;
      };

      testScript = ''
        machine.wait_for_unit("shoko.service")
        machine.wait_for_open_port(8111)
        machine.succeed("curl --fail http://localhost:8111")
      '';

      meta.maintainers = with lib.maintainers; [ nanoyaki ];
    }
  );

  withPlugins = runTest (
    { pkgs, lib, ... }:

    {
      name = "Shoko with plugins";

      nodes.machine = {
        services.shoko = {
          enable = true;
          plugins = [ pkgs.luarenamer ];
        };
      };

      testScript = ''
        machine.wait_for_unit("shoko.service")
        machine.wait_for_open_port(8111)
        machine.succeed("curl --fail http://localhost:8111")

        with subtest("Plugins installed at runtime are kept"):
            machine.succeed("mkdir /var/lib/shoko/plugins/runtime")
            machine.succeed("systemctl restart shoko.service")
            machine.wait_for_open_port(8111)
            machine.succeed("test -d /var/lib/shoko/plugins/runtime")
            machine.succeed("test -e /var/lib/shoko/plugins/${pkgs.luarenamer.name}/LuaRenamer.dll")
      '';

      meta.maintainers = with lib.maintainers; [ nanoyaki ];
    }
  );
}
