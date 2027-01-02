{
  pkgs,
  lib,
  ...
}:

let
  # Evaluate a unit section with a single setting and report whether the
  # configuration still evaluates. Resource-control values that systemd itself
  # cannot parse are reported and then ignored by systemd, leaving the unit with
  # no limit, so they must be refused here instead.
  settingEvaluates =
    unitType: section: setting: value:
    let
      nixos = pkgs.nixos {
        system.stateVersion = lib.trivial.release;
        systemd.${unitType}.systemd-test-nixos.${section}.${setting} = value;
      };
    in
    (builtins.tryEval nixos.config.systemd.${unitType}.systemd-test-nixos.${section}.${setting})
    .success;

  serviceSetting = settingEvaluates "services" "serviceConfig";

  expectSettings = setting: expected: {
    expr = lib.mapAttrs (value: _: serviceSetting setting value) expected;
    inherit expected;
  };

  # systemd.mounts is a list of units rather than an attribute set.
  mountSettingEvaluates =
    setting: value:
    let
      nixos = pkgs.nixos {
        system.stateVersion = lib.trivial.release;
        systemd.mounts = [
          {
            what = "/dev/null";
            where = "/mnt/systemd-test-nixos";
            mountConfig.${setting} = value;
          }
        ];
      };
    in
    (builtins.tryEval (lib.head nixos.config.systemd.mounts).mountConfig.${setting}).success;

  failures = lib.runTests {
    # Merging two non-list definitions must still result in an error
    # about a conflicting definition.
    test-unitOption-merging-non-lists-conflict =
      let
        nixos = pkgs.nixos {
          system.stateVersion = lib.trivial.release;
          systemd.services.systemd-test-nixos = {
            serviceConfig = lib.mkMerge [
              { StateDirectory = "foo"; }
              { StateDirectory = "bar"; }
            ];
          };
        };
      in
      {
        expr =
          (builtins.tryEval (nixos.config.systemd.services.systemd-test-nixos.serviceConfig.StateDirectory))
          .success;
        expected = false;
      };

    # Merging must lift non-list definitions to a list
    # if at least one of them is a list.
    test-unitOption-merging-list-non-list-append =
      let
        nixos = pkgs.nixos {
          system.stateVersion = lib.trivial.release;
          systemd.services.systemd-test-nixos = {
            serviceConfig = lib.mkMerge [
              { StateDirectory = "foo"; }
              { StateDirectory = [ "bar" ]; }
            ];
          };
        };
      in
      {
        expr = nixos.config.systemd.services.systemd-test-nixos.serviceConfig.StateDirectory;
        expected = [
          "foo"
          "bar"
        ];
      };

    # Each test maps a value to whether the configuration should evaluate. The
    # values systemd itself would refuse are reported and then ignored by
    # systemd, leaving the unit with no limit, so they must fail here.
    test-resource-control-memory = expectSettings "MemoryMax" {
      "13G" = true;
      "1.5G" = true;
      "10.M" = true;
      "1G500M" = true;
      "20%" = true;
      "100%" = true;
      "infinity" = true;
      "" = true;
      "13GB" = false;
      "13g" = false;
      "500M1G" = false;
      "150%" = false;
      "05%" = false;
      "12.555%" = false;
      # Zero is out of range for MemoryMax and MemoryHigh, and "0.4" truncates
      # to zero bytes.
      "0" = false;
      "0%" = false;
      "0.4" = false;
    };

    # Zero is allowed for the minimum and swap settings.
    test-resource-control-memory-zero = {
      expr = {
        low = serviceSetting "MemoryLow" "0";
        swap = serviceSetting "MemorySwapMax" "0";
        high = serviceSetting "MemoryHigh" "0";
      };
      expected = {
        low = true;
        swap = true;
        high = false;
      };
    };

    # Units are written with toOption, which renders booleans as "true" and
    # "false" rather than as toString's "1" and "", and a list as one line per
    # element.
    test-resource-control-value-types = {
      expr = {
        true = serviceSetting "MemoryMax" true;
        false = serviceSetting "MemoryMax" false;
        null = serviceSetting "MemoryMax" null;
        int = serviceSetting "TasksMax" 4096;
        list = serviceSetting "MemoryMax" [
          "1G"
          "2G"
        ];
        listWithInvalid = serviceSetting "MemoryMax" [
          "1G"
          "2GB"
        ];
      };
      expected = {
        true = false;
        false = false;
        null = true;
        int = true;
        list = true;
        listWithInvalid = false;
      };
    };

    # CPUQuota is the one percentage that may exceed 100%, but it must be
    # positive.
    test-resource-control-cpu-quota = expectSettings "CPUQuota" {
      "100%" = true;
      "475%" = true;
      "12.55%" = true;
      "0%" = false;
      "05%" = false;
      "475" = false;
      "12.555%" = false;
      "infinity" = false;
    };

    test-resource-control-tasks-max = expectSettings "TasksMax" {
      "4096" = true;
      "80%" = true;
      "0%" = true;
      "infinity" = true;
      "0" = false;
      "150%" = false;
      "4096M" = false;
    };

    # The byte-based resource limits take a soft:hard pair, soft no higher than
    # hard.
    test-resource-control-rlimit = expectSettings "LimitMEMLOCK" {
      "64M" = true;
      "infinity" = true;
      "64M:128M" = true;
      "64M:64M" = true;
      "64M:infinity" = true;
      "128M:64M" = false;
      "infinity:64M" = false;
      "64MB" = false;
      "64M:" = false;
      "64M:128M:256M" = false;
    };

    # Resource control applies to these unit types too.
    test-resource-control-other-unit-types = {
      expr = {
        slice = settingEvaluates "slices" "sliceConfig" "MemoryMax" "2GB";
        socket = settingEvaluates "sockets" "socketConfig" "MemoryMax" "1GB";
        mount = mountSettingEvaluates "MemoryMax" "1GB";
      };
      expected = {
        slice = false;
        socket = false;
        mount = false;
      };
    };
  };
in

lib.debug.throwTestFailures {
  inherit failures;
  description = "systemd unit tests";
}
