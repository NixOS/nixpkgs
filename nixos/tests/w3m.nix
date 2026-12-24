{ lib, pkgs, ... }:

let
  page = pkgs.writeText "index.html" /* html */ ''
    <html>
      <body>
        <h1>Hello, w3m</h1>
        <a href="https://nixos.org">NixOS</a>
      </body>
    </html>
  '';
in
{
  name = "w3m";

  meta.maintainers = with lib.maintainers; [
    anthonyroussel
    toastal
  ];

  containers.machine = {
    programs.w3m = {
      enable = true;
      settings = {
        tabstop = 4;
        color = false;
        use_mouse = true;
        display_link_number = true;
      };
    };
  };

  testScript = /* python */ ''
    machine.wait_for_unit("multi-user.target")

    with subtest("settings are written to /etc/w3m/config"):
        machine.succeed("grep -qx 'tabstop 4' /etc/w3m/config")
        machine.succeed("grep -qx 'color 0' /etc/w3m/config")
        machine.succeed("grep -qx 'use_mouse 1' /etc/w3m/config")

    with subtest("w3m reads /etc/w3m/config"):
        out = machine.succeed("w3m -dump ${page}")
        assert "Hello, w3m" in out
        assert "[1] https://nixos.org" in out
  '';
}
