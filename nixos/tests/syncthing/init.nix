{ lib, pkgs, ... }:
let

  testId = "7CFNTQM-IMTJBHJ-3UWRDIU-ZGQJFR6-VCXZ3NB-XUH3KZO-N52ITXR-LAIYUAU";

in
{
  name = "syncthing-init";
  meta.maintainers = with lib.maintainers; [
    lassulus
    me-and
  ];

  containers.machine = {
    services.syncthing = {
      enable = true;
      apiKeyFile = "${pkgs.writeText "syncthing-init-test-apiKeyFile" "theNewCustomApiKey"}";
      settings.devices.testDevice = {
        id = testId;
      };
      settings.folders.testFolder = {
        path = "/tmp/test";
        devices = [ "testDevice" ];
      };
      settings.gui.user = "guiUser";
    };
  };

  testScript = ''
    machine.wait_for_unit("syncthing-init.service")
    config = machine.succeed("cat /var/lib/syncthing/.config/syncthing/config.xml")

    t.assertIn("testFolder", config, "Test Folder Missing")
    t.assertIn("${testId}", config, "Test ID Missing")
    t.assertIn("guiUser", config, "GUI User Missing")
    t.assertIn("theNewCustomApiKey", config, "Wrong API Key")
  '';
}
