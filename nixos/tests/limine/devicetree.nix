{ lib, pkgs, ... }:
let
  # The root node only carries a marker, so on aarch64 Linux still finds the
  # devices through the firmware's ACPI tables. Both blobs are at the same path
  # in their package, as blobs below a vendor directory are.
  dtbs =
    name:
    pkgs.runCommand "dtbs-${name}" { nativeBuildInputs = [ pkgs.buildPackages.dtc ]; } ''
      mkdir -p $out/vendor
      echo '/dts-v1/; / { nixos-test = "${name}"; chosen { }; };' \
        | dtc -I dts -O dtb -o $out/vendor/board.dtb
    '';
  deviceTree = name: {
    enable = true;
    name = "vendor/board.dtb";
    package = lib.mkForce (dtbs name);
  };
  # Booted with Limine.
  names = [
    "a"
    "b"
  ];
in
{
  name = "devicetree";
  meta = {
    inherit (pkgs.limine.meta) maintainers;
  };

  nodes.machine =
    { ... }:
    {
      virtualisation.useBootLoader = true;
      virtualisation.useEFIBoot = true;

      boot.loader.limine.enable = true;
      boot.loader.limine.efiSupport = true;
      boot.loader.timeout = 0;

      environment.systemPackages = [ pkgs.dtc ];

      specialisation =
        lib.genAttrs names (name: {
          configuration.hardware.deviceTree = deviceTree name;
        })
        // {
          # Records its blob like generations built with systemd-boot did.
          systemdBoot.configuration = {
            hardware.deviceTree = deviceTree "systemdBoot";
            boot.loader.limine.enable = lib.mkForce false;
            boot.loader.systemd-boot.enable = true;
          };
        };
    };

  testScript =
    { nodes, ... }:
    let
      specialisations = lib.genAttrs (names ++ [ "systemdBoot" ]) (name: {
        toplevel = nodes.machine.specialisation.${name}.configuration.system.build.toplevel;
        dtb = "${dtbs name}/vendor/board.dtb";
        installed = "${baseNameOf (dtbs name)}-vendor-board.dtb";
      });
    in
    ''
      specialisations = ${builtins.toJSON specialisations}
      names = ${builtins.toJSON names}

      machine.start()
      machine.wait_for_unit("multi-user.target")

      conf = machine.succeed("cat /boot/limine/limine.conf")
      dtb_paths = [line for line in conf.splitlines() if line.startswith("dtb_path: ")]
      assert len(dtb_paths) == len(specialisations), conf

      for name, spec in specialisations.items():
          with subtest(f"Specialisation {name} installs its own devicetree blob"):
              assert any(
                  line.startswith(f"dtb_path: boot():/limine/dtbs/{spec['installed']}#")
                  for line in dtb_paths
              ), conf
              machine.succeed(f"cmp /boot/limine/dtbs/{spec['installed']} {spec['dtb']}")
    ''
    # Limine passes devicetree blobs to Linux only on non-x86 platforms.
    + lib.optionalString (!pkgs.stdenv.hostPlatform.isx86) ''
      with subtest("Without a devicetree blob, Linux gets the firmware's"):
          machine.fail("fdtget /sys/firmware/fdt / nixos-test")

      for name in names:
          spec = specialisations[name]
          with subtest(f"Linux gets the devicetree blob of specialisation {name}"):
              machine.succeed(f"{spec['toplevel']}/bin/switch-to-configuration boot")
              machine.shutdown()
              machine.start()
              machine.wait_for_unit("multi-user.target")
              booted = machine.succeed("readlink /run/booted-system").strip()
              assert booted == spec["toplevel"], booted
              marker = machine.succeed("fdtget /sys/firmware/fdt / nixos-test").strip()
              assert marker == name, marker
    '';
}
