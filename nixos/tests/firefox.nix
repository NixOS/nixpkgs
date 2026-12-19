{
  lib,
  pkgs,
  firefoxPackage,
  wayland,
  ...
}:
{
  _module.args.wayland = lib.mkDefault false;

  name = firefoxPackage.pname + lib.optionalString wayland "-wayland";

  meta = with pkgs.lib.maintainers; {
    maintainers = [ shlevy ];
  };

  containers.machine =
    { ... }:
    let
      busAddress = "unix:path=/run/firefox/bus";
    in
    {
      imports = [ (if wayland then ./common/wayland.nix else ./common/x11.nix) ];

      environment.variables = lib.mkIf wayland {
        MOZ_ENABLE_WAYLAND = "1";
        DBUS_SESSION_BUS_ADDRESS = busAddress;
      };

      # The second Firefox invocation uses D-Bus to open a tab in the first.
      systemd.services.firefox-session-bus = lib.mkIf wayland {
        wantedBy = [ "multi-user.target" ];
        before = [ "test-wayland.service" ];
        serviceConfig = {
          RuntimeDirectory = "firefox";
          Type = "forking";
          ExecStart = "${lib.getExe' pkgs.dbus "dbus-daemon"} --session --fork --address=${busAddress}";
        };
      };

      programs.firefox = {
        enable = true;
        preferences."media.autoplay.default" = 0;
        package = firefoxPackage;
      };

      services.pipewire = {
        enable = false;
        alsa.enable = false;
        pulse.enable = false;
      };

      services.pulseaudio = {
        enable = true;
        systemWide = true;
        extraConfig = ''
          load-module module-null-sink sink_name=recorder
          set-default-sink recorder
        '';
      };

      users.users.root.extraGroups = [ "pulse-access" ];

      systemd.services.pulseaudio.wantedBy = [ "multi-user.target" ];

      systemd.services.audio-recorder = {
        description = "Record NixOS test audio to /tmp/record.wav";
        after = [ "pulseaudio.service" ];
        requires = [ "pulseaudio.service" ];
        script = ''
          ${pkgs.pulseaudio}/bin/parec \
            --device=recorder.monitor \
            --file-format=wav \
            /tmp/record.wav
        '';
      };

    };

  testScript =
    let
      exe = lib.getExe firefoxPackage;
    in
    ''
      from contextlib import contextmanager
      from datetime import timedelta


      @contextmanager
      def record_audio(machine: BaseMachine):
          """
          Perform actions while recording the
          machine audio output.
          """
          machine.systemctl("start audio-recorder")
          yield
          machine.systemctl("stop audio-recorder")


      def wait_for_sound(machine: BaseMachine):
          """
          Wait until any sound has been emitted.
          """
          machine.wait_for_file("/tmp/record.wav")
          while True:
              # Get at most 2M of the recording
              machine.execute("tail -c 2M /tmp/record.wav > /tmp/last")
              # Get the exact size
              size = int(machine.succeed("stat -c '%s' /tmp/last").strip())
              # Compare it against /dev/zero using `cmp` (skipping 50B of WAVE header).
              # If some non-NULL bytes are found it returns 1.
              status, output = machine.execute(
                  f"cmp -i 50 -n {size - 50} /tmp/last /dev/zero 2>&1"
              )
              if status == 1:
                  break
              machine.sleep(duration=timedelta(seconds=2))


      machine.wait_for_display()

      with subtest("Wait until Firefox has finished loading the Valgrind docs page"):
          machine.execute(
              "${exe} file://${pkgs.valgrind.doc}/share/doc/valgrind/html/index.html >&2 &"
          )
          machine.wait_for_window("Valgrind")
          machine.sleep(duration=timedelta(seconds=40))

      with subtest("Check whether Firefox can play sound"):
          with record_audio(machine):
              machine.succeed(
                  "${exe} file://${pkgs.sound-theme-freedesktop}/share/sounds/freedesktop/stereo/phone-incoming-call.oga >&2 &"
              )
              wait_for_sound(machine)
          machine.copy_from_machine("/tmp/record.wav")

      with subtest("Close sound test tab"):
          machine.send_key("ctrl-w")

      with subtest("Close default browser prompt"):
          machine.send_key("spc")

      with subtest("Wait until Firefox draws the developer tool panel"):
          machine.sleep(duration=timedelta(seconds=10))
          machine.wait_for_window("Valgrind")
          machine.screenshot("screen")
    '';

}
