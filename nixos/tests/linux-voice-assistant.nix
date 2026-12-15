{ lib, pkgs, ... }:

{
  name = "linux-voice-assistant";
  meta.maintainers = with lib.maintainers; [ charludo ];

  nodes = {
    machine =
      { config, ... }:
      let
        okayNabu = "${config.services.linux-voice-assistant.package}/${pkgs.python3.sitePackages}/wakewords/internal/microwakeword/okay_nabu";
      in
      {
        services.pulseaudio = {
          enable = true;
          systemWide = true;
          extraConfig = "load-module module-null-sink";
        };

        services.linux-voice-assistant = {
          enable = true;
          name = "Kitchen";
          openFirewall = true;
          # LVA advertises the address of the default-route interface, which is the unreachable QEMU NAT one.
          extraArgs = [
            "--network-interface"
            "eth1"
            "--wake-model"
            "hey_jarvis"
            "--wake-model-2"
            "computer"
          ];
          audioInputDevice = "Null Output";
          wakeWords = {
            hey_jarvis = { };
            computer = {
              model = "${okayNabu}.tflite";
              manifest = pkgs.runCommand "computer.json" { nativeBuildInputs = [ pkgs.jq ]; } ''
                jq '.wake_word = "Computer" | .model = "computer.tflite"' \
                  ${okayNabu}.json > $out
              '';
            };
          };
        };

        systemd.services.pulseaudio.wantedBy = [ "multi-user.target" ];
        users.users.linux-voice-assistant.extraGroups = [ "pulse-access" ];
        systemd.services.linux-voice-assistant.environment.PULSE_SERVER = "unix:/run/pulse/native";
      };

    client = { };
  };

  testScript = # python
    ''
      start_all()
      machine.wait_for_unit("linux-voice-assistant.service")
      machine.wait_until_succeeds("ss --listening --tcp --numeric | grep -q :6053")
      machine.wait_for_file("/var/lib/linux-voice-assistant/preferences.json")
      machine.succeed("systemctl show -p NRestarts --value linux-voice-assistant.service | grep -qx 0")

      client.wait_for_unit("multi-user.target")
      client.wait_until_succeeds("${
        pkgs.writers.writePython3 "check-linux-voice-assistant"
          { libraries = [ pkgs.python3Packages.aioesphomeapi ]; }
          # python
          ''
            import asyncio

            from aioesphomeapi import APIClient


            async def main():
                client = APIClient("machine", 6053, None)
                await asyncio.wait_for(client.connect(login=True), 10)

                info = await asyncio.wait_for(client.device_info(), 10)
                assert info.friendly_name == "Kitchen", info

                config = await client.get_voice_assistant_configuration(timeout=10)
                available = sorted(ww.id for ww in config.available_wake_words)
                expected = ["Custom - MWW - Computer", "Internal - MWW - Hey Jarvis"]
                assert available == expected, available
                active = sorted(config.active_wake_words)
                assert active == expected, active

                await client.disconnect()


            asyncio.run(main())
          ''
      }")
    '';
}
