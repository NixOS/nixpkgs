{ lib, ... }:
{
  _class = "nixosTest";
  name = "fcron-modular";
  meta.maintainers = [ lib.maintainers.guelakais ];

  nodes.machine =
    { pkgs, ... }:
    {
      users.users.fcron = {
        isSystemUser = true;
        group = "fcron";
        home = "/var/spool/fcron";
      };
      users.groups.fcron = { };

      system.services.fcron = {
        imports = [ pkgs.fcron.services.default ];
        fcron.systab = ''
          @ 5s touch /tmp/fcron-executed
        '';
      };
    };

  testScript = ''
    machine.wait_for_unit("fcron.service")
    machine.wait_until_succeeds("test -e /tmp/fcron-executed")
  '';
}
