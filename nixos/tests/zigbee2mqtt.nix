{
  lib,
  pkgs,
  ...
}:

{
  name = "zigbee2mqtt";
  containers.machine = {
    systemd.services.dummy-serial = {
      wantedBy = [
        "multi-user.target"
      ];
      serviceConfig = {
        ExecStart = "${pkgs.socat}/bin/socat pty,link=/dev/ttyACM0,mode=666 pty,link=/dev/ttyACM1";
      };
    };

    services.zigbee2mqtt.instances = {
      first = {
        enable = true;
        settings.serial.port = "/dev/ttyACM0";
      };
      second = {
        enable = true;
        settings.mqtt.base_topic = "zigbee2mqtt-second";
        settings.serial.port = "/dev/ttyACM1";
      };
    };

    # the dummy serial devices are pseudo-terminals, which the device
    # allowlist cannot refer to
    systemd.services."zigbee2mqtt-first".serviceConfig.DevicePolicy = lib.mkForce "auto";
    systemd.services."zigbee2mqtt-second".serviceConfig.DevicePolicy = lib.mkForce "auto";
  };

  # the deprecated top-level options must keep configuring a single
  # "default" instance, with the historical unit name, data directory
  # and user account, and with plain (non-mkForce) settings
  containers.legacy = {
    services.zigbee2mqtt.enable = true;
    # Keep the port distinct from the preset default (/dev/ttyACM0).
    # Matching the preset would let the test pass with broken forwarding.
    services.zigbee2mqtt.settings.serial.port = "/dev/ttyACM1";

    systemd.services.zigbee2mqtt.serviceConfig.DevicePolicy = lib.mkForce "auto";
  };

  testScript =
    { nodes, ... }:
    ''
      machine.wait_for_unit("multi-user.target")
      machine.wait_until_fails("systemctl status zigbee2mqtt-first.service")
      machine.wait_until_fails("systemctl status zigbee2mqtt-second.service")
      machine.succeed(
          "journalctl -eu zigbee2mqtt-first | grep 'No valid USB adapter found'"
      )
      machine.succeed(
          "journalctl -eu zigbee2mqtt-second | grep 'No valid USB adapter found'"
      )

      # every instance keeps its own state directory, user and configuration
      machine.succeed("test -d /var/lib/zigbee2mqtt-first && test -d /var/lib/zigbee2mqtt-second")
      machine.succeed(
          "grep -m1 '^  base_topic: zigbee2mqtt$' /var/lib/zigbee2mqtt-first/configuration.yaml"
      )
      machine.succeed(
          "grep -m1 '^  base_topic: zigbee2mqtt-second$' /var/lib/zigbee2mqtt-second/configuration.yaml"
      )
      machine.succeed(
          "[ \"$(stat -c %U /var/lib/zigbee2mqtt-first)\" = zigbee2mqtt-first ]"
      )
      machine.succeed(
          "[ \"$(stat -c %U /var/lib/zigbee2mqtt-second)\" = zigbee2mqtt-second ]"
      )

      machine.log(machine.succeed("systemd-analyze security zigbee2mqtt-first.service"))
      machine.log(machine.succeed("systemd-analyze security zigbee2mqtt-second.service"))

      legacy.wait_for_unit("multi-user.target")
      legacy.wait_until_fails("systemctl status zigbee2mqtt.service")
      legacy.succeed(
          "journalctl -eu zigbee2mqtt | grep 'No valid USB adapter found'"
      )
      legacy.succeed("test -d /var/lib/zigbee2mqtt")
      legacy.succeed("[ \"$(stat -c %U /var/lib/zigbee2mqtt)\" = zigbee2mqtt ]")
      legacy.succeed("grep -q '^  port: /dev/ttyACM1$' /var/lib/zigbee2mqtt/configuration.yaml")
      legacy.log(legacy.succeed("systemd-analyze security zigbee2mqtt.service"))
    '';
}
