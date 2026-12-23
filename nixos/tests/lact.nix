{ lib, pkgs, ... }:
let
  gpu = "1002:744C-1DA2:E471-0000:03:00.0";
in
{
  name = "lact";
  meta = {
    inherit (pkgs.lact.meta) maintainers;
  };

  nodes = {
    machine.services.lact.enable = true;

    declarative =
      { pkgs, ... }:
      {
        programs.gamemode.enable = true;

        services.lact = {
          enable = true;
          settings = {
            auto_switch_profiles = true;
            gpus.${gpu} = {
              fan_control_enabled = true;
              fan_control_settings = {
                mode = "curve";
                static_speed = 0.5;
                temperature_key = "edge";
                interval_ms = 500;
                curve = {
                  "40" = 0.3;
                  "80" = 1.0;
                };
              };
            };
            profiles.gaming.rule.type = "gamemode";
          };
        };

        systemd.services.lactd.environment._LACT_DRM_SYSFS_PATH =
          "${pkgs.lact.src}/tests/snapshots/amd/rx7900xtx";

        users.users.alice = {
          isNormalUser = true;
          extraGroups = [ "wheel" ];
          linger = true;
          uid = 1000;
        };
      };
  };

  testScript =
    { nodes, ... }:
    let
      declaredConfig = nodes.declarative.environment.etc."lact/config.yaml".source;
    in
    ''
      start_all()

      machine.wait_for_unit("lactd.service")
      machine.wait_for_file("/run/lactd.sock")
      machine.succeed("lact cli list")
      machine.succeed("grep -xF \"$(grep '^version:' ${declaredConfig})\" /etc/lact/config.yaml")

      declarative.wait_for_unit("lactd.service")
      declarative.wait_until_succeeds("su - alice -c 'lact cli list' | grep -F '${gpu}'", timeout=30)

      with subtest("the declared configuration is loaded"):
          declarative.succeed("su - alice -c 'lact cli profile list' | grep gaming")
          declarative.succeed("grep -E '^ +40: 0.3$' /etc/lact/config.yaml")
          declarative.succeed("systemctl show -P NRestarts lactd.service | grep -x 0")

      with subtest("the daemon can save its configuration"):
          declarative.succeed("lact cli profile auto-switch disable")
          declarative.succeed("grep 'auto_switch_profiles: false' /etc/lact/config.yaml")
          declarative.succeed("lact cli profile auto-switch enable")

      with subtest("profiles switch when gamemode is active"):
          declarative.wait_for_unit("user@1000.service")
          declarative.fail("lact cli profile get | grep gaming")
          declarative.succeed("systemd-run --user --machine=alice@ --unit=game ${lib.getExe' pkgs.gamemode "gamemoderun"} ${lib.getExe' pkgs.coreutils "sleep"} infinity")
          declarative.wait_until_succeeds("lact cli profile get | grep gaming", timeout=30)
    '';
}
