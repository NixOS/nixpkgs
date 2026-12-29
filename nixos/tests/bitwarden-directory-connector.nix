{ pkgs, ... }:
let
  userPassword = "user-password";
in
{
  name = "bitwarden-directory-connector";
  meta = {
    inherit (pkgs.bitwarden-directory-connector.meta) maintainers;
  };

  nodes.machine =
    { pkgs, ... }:
    {
      services.oo7.enable = true;

      users.users.charlie = {
        isNormalUser = true;
        password = userPassword;
      };

      environment = {
        systemPackages = [
          pkgs.bitwarden-directory-connector
          pkgs.cage
        ];
        variables.NIXOS_OZONE_WL = "1";
      };

      hardware.graphics.enable = true;
      virtualisation = {
        memorySize = 2048;
        qemu.options = [ "-vga virtio" ];
      };
    };

  enableOCR = true;

  testScript = ''
    machine.wait_until_tty_matches("1", "login: ")
    machine.send_chars("charlie\n")
    machine.wait_until_tty_matches("1", "Password: ")
    machine.send_chars("${userPassword}\n")
    machine.wait_until_succeeds("pgrep -u charlie bash")
    machine.wait_for_unit("oo7-daemon.service", "charlie")

    machine.send_chars("cage bitwarden-directory-connector\n")
    machine.wait_for_text("Log in with an organization API key")
    machine.screenshot("login")
  '';
}
