{
  pkgs,
  lib ? pkgs.lib,
}:

let
  failedAssertions =
    rebootWindow: overrides:
    let
      system = pkgs.nixos {
        boot.loader.grub.enable = false;
        fileSystems."/" = {
          device = "none";
          fsType = "tmpfs";
        };
        system.stateVersion = lib.trivial.release;
        system.autoUpgrade = {
          enable = true;
          allowReboot = true;
          inherit rebootWindow;
        }
        // overrides;
      };
    in
    map (entry: entry.message) (lib.filter (entry: !entry.assertion) system.config.assertions);

  equalBounds = {
    lower = "05:00";
    upper = "05:00";
  };
in
assert lib.any (lib.hasInfix "system.autoUpgrade.rebootWindow") (failedAssertions equalBounds { });
assert failedAssertions equalBounds { allowReboot = false; } == [ ];
assert failedAssertions equalBounds { enable = false; } == [ ];
assert failedAssertions null { } == [ ];
assert
  failedAssertions {
    lower = "01:00";
    upper = "05:00";
  } { } == [ ];
assert
  failedAssertions {
    lower = "23:00";
    upper = "05:00";
  } { } == [ ];
pkgs.emptyFile
