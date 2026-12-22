# Run a NixOS test in Rewind VM, so runs give the same result each time.
{
  config,
  hostPkgs,
  lib,
  ...
}:
let
  inherit (lib) types mkOption;
  cfg = config.rewind;
  names = lib.attrNames config.rewindvms;
  name = lib.head names;
  node = config.rewindvms.${name};
  init = "${node.system.build.toplevel}/init";
  cpuVendors = [
    "amd"
    "intel"
  ];
in
{
  options.rewindvms = mkOption {
    type = types.lazyAttrsOf config.rewindNode.type;
    default = { };
    visible = "shallow";
    description = ''
      The NixOS configuration of the machine that runs in Rewind VM, a deterministic VM.
      It must have exactly one attribute, as the VM runs one system.
      The test can then have no [{option}`nodes`](#test-opt-nodes).
      [{option}`containers`](#test-opt-containers) of the test run in the VM.

      The VM boots this system, and the test script runs as root in this system.
      The system has no kernel of its own: it runs the kernel of Rewind VM, which has no loadable modules.
      The builder must have the system features `kvm` and `rewind-<vendor>`, where `<vendor>` is [{option}`rewind.vm.cpuVendor`](#test-opt-rewind.vm.cpuVendor).
    '';
  };

  options.rewind = {
    package = lib.mkPackageOption hostPkgs "rewindvm" { };

    vm = mkOption {
      description = "The machine of the VM, as given to `rewindvm.lib.inRewind`.";
      example = lib.literalExpression ''
        {
          seed = 1;
          cpuVendor = "intel";
        }
      '';
      default = { };
      type = types.submodule {
        freeformType = types.attrsOf types.raw;
        options = {
          epoch = mkOption {
            type = types.int;
            default = 1790985600;
            description = "The wall clock of the VM at boot, in seconds since the Unix epoch.";
          };
          clock = mkOption {
            type = types.enum [
              "branches"
              "exits"
            ];
            default = "exits";
            description = ''
              What moves the clock of the VM in addition to exits: the branch counter of the builder (`"branches"`), or nothing (`"exits"`).
              `"exits"` needs no performance counter on the builder.
              With `"exits"`, the clock stops while the VM runs without exits. A program that spins until a time passes then hangs the test.
              `"branches"` needs the performance counters of the builder in the sandbox, see [Running tests in Rewind VM](#ssec-nixos-test-rewind).
            '';
          };
          mem = mkOption {
            type = types.ints.positive;
            default = 3072;
            description = "The VM's memory, in MiB. The build directory is in memory too.";
          };
          cores = mkOption {
            type = types.ints.positive;
            default = 1;
            description = "The number of CPUs that the VM reports. The VM has one vCPU, so a higher value makes for threads awaiting one another.";
          };
          cpuVendor = mkOption {
            type = types.nullOr (types.enum cpuVendors);
            default = null;
            description = ''
              The CPU vendor of the builder. Run results differ by CPU vendor, so the vendor is part of the test derivation. The test builds only on a builder with system feature `rewind-<vendor>`.
              The test attributes `amd.<seed>` and `intel.<seed>` set this option and `seed`.
            '';
          };
        };
      };
    };
  };

  config = lib.mkIf (config.rewindvms != { }) {
    assertions = [
      {
        assertion = lib.length names == 1;
        message = "`rewindvms` must have exactly one machine, because Rewind VM runs one system. It has: ${lib.concatStringsSep ", " names}.";
      }
      {
        assertion = config.nodes == { };
        message = "A test with `rewindvms` cannot have `nodes`.";
      }
      {
        assertion = cfg.vm.cpuVendor != null;
        message = "`rewind.vm.cpuVendor` is not set. Build the attribute `amd.<seed>` or `intel.<seed>` of the test, for example `amd.0`.";
      }
    ];

    # The driver runs in the VM, so systemd-nspawn needs no `uid-range`.
    requiredFeatures.uid-range = lib.mkDefault false;

    rawTestDerivation = lib.mkForce (
      lib.overrideDerivation
        (cfg.package.lib.inRewind cfg.vm (hostPkgs.stdenv.mkDerivation config.rawTestDerivationArg))
        (_: {
          rewindBoot = init;
        })
    );

    # `<test>.<vendor>.<seed>`, with `seed` in 0-16
    passthru = lib.genAttrs cpuVendors (
      cpuVendor:
      lib.genList (
        seed:
        config.passthru.extend {
          modules = [
            {
              rewind.vm = {
                cpuVendor = lib.mkForce cpuVendor;
                seed = lib.mkForce seed;
              };
            }
          ];
        }
      ) 17
    );

    driverConfiguration.rewind = lib.mapAttrs (n: _: {
      name = n;
      start_script = init;
    }) config.rewindvms;
  };
}
