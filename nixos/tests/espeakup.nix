{ lib, ... }:
{
  name = "espeakup";
  meta.maintainers = with lib.maintainers; [ jpavonabian ];

  nodes.machine = {
    services.espeakup = {
      enable = true;
      defaultVoice = "es";
    };

    # espeak-ng needs an ALSA device to open. A dummy sound card also makes
    # udev activate sound.target, which pulls in espeakup.service.
    boot.kernelModules = [ "snd-dummy" ];
  };

  testScript = ''
    import datetime as dt

    machine.wait_for_unit("multi-user.target")

    with subtest("speakup kernel side is loaded"):
        machine.succeed("lsmod | grep -q '^speakup_soft'")
        machine.succeed("test -c /dev/softsynth")

    with subtest("espeakup is running and attached to speakup"):
        machine.wait_for_unit("espeakup.service")
        pid = machine.succeed("systemctl show -P MainPID espeakup.service").strip()
        # espeakup prefers the Unicode device and falls back to the plain one.
        machine.wait_until_succeeds(f"readlink /proc/{pid}/fd/* | grep -qE '^/dev/softsynthu?$'", timeout=dt.timedelta(seconds=30))

    with subtest("defaultVoice is passed to espeakup"):
        machine.succeed(f"tr '\\0' ' ' < /proc/{pid}/cmdline | grep -q -- '--default-voice=es'")
  '';
}
