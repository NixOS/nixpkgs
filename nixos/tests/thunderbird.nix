{
  name = "thunderbird";

  containers.machine = {
    imports = [ ./common/x11.nix ];
    programs.thunderbird.enable = true;
  };

  enableOCR = true;

  testScript = ''
    machine.wait_for_x()
    machine.succeed("thunderbird >&2 &")
    machine.wait_for_window("Thunderbird")
    machine.wait_for_text("Add your email address")
    machine.screenshot("startup")
  '';
}
