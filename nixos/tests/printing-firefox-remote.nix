{
  pkgs,
  lib,
  ...
}:

{
  name = "printing-firefox-remote";

  meta = {
    maintainers = with lib.maintainers; [
      kafu-densha
    ];
  };

  nodes = {
    server = { ... }: {
      services.printing = {
        enable = true;
        stateless = true;
        startWhenNeeded = false;
        openFirewall = true;
        defaultShared = true;
        allowFrom = [ "all" ];
        listenAddresses = [ "*:631" ];
      };

      hardware.printers = {
        ensurePrinters = [
          {
            name = "test-printer";
            model = "raw";
            deviceUri = "file:/dev/null";
          }
        ];
      };
    };

    client = { ... }: {
      imports = [
        ./common/x11.nix
      ];

      environment.etc = {
        "cups/lpoptions".text = "Default test-printer";
        "cups/client.conf".text = ''
          ServerName server
          Encryption Always
        '';
      };
    };
  };

  enableOCR = true;

  testScript =
    let
      testFile = pkgs.writeText "test.txt" ''
        test print
        test
      '';
    in
    ''
      start_all()

      server.wait_for_unit("cups.service")
      server.wait_for_open_port(631)

      client.wait_for_x()
      client.execute(
        "xterm -e '${lib.getExe pkgs.firefox} ${testFile}' >&2 &"
      )
      client.wait_for_window("Firefox")

      client.wait_for_text("test print")
      client.send_key("ctrl-p")
      client.wait_for_text("test-printer")
      client.send_key("ret")

      server.wait_until_succeeds('journalctl --grep "Job completed" -u cups', timeout=20)
    '';
}
