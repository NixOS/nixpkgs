# Derivations that build in Rewind VM, with the NixOS machine inside.
{
  lib,
  runtimeShell,
  runCommand,
  writeText,
  closureInfo,
  jq,
  rewindvm,
  src,
}:
let
  # The CPU vendors used in the host and guests. These give different runs.
  cpuVendors = [
    "amd"
    "intel"
  ];

  uidRange = "uid-range";

  # whether `drv` wants the `uid-range` sandbox
  uidRangeAsked = drv: lib.elem uidRange (drv.drvAttrs.requiredSystemFeatures or [ ]);

  # features `drv` needs, minus `uid-range`
  hostFeatures = drv: lib.remove uidRange (drv.drvAttrs.requiredSystemFeatures or [ ]);

  machineOf =
    {
      # The CPU vendor of the builder.
      cpuVendor,
      # The wall clock of the VM at boot, in seconds since the Unix epoch.
      # Required: the default of `rewind` is the start of today.
      epoch,
      # The seed of the randomness of the VM.
      seed ? 0,
      # The thread schedule. 0 is the schedule without perturbation.
      schedule ? 0,
      # What moves the clock of the VM in addition to exits: the branch
      # counter of the builder ("branches"), or nothing ("exits").
      clock ? "branches",
      # The CPU: x86-64-v3 ("v3"), or v3 without ERMS/PREFETCHW ("v3-compat").
      cpu ? "v3-compat",
      # The number of CPUs that the VM reports. (It has one vCPU.)
      cores ? 1,
      # VM memory in MiB. The build directory and outputs are in memory too.
      mem ? 1024,
    }:
    assert lib.assertMsg (builtins.isInt epoch) "rewind: epoch is seconds since the Unix epoch";
    assert lib.assertOneOf "clock" clock [
      "branches"
      "exits"
    ];
    assert lib.assertOneOf "cpu" cpu [
      "v3"
      "v3-compat"
    ];
    assert lib.assertOneOf "cpuVendor" cpuVendor cpuVendors;
    {
      inherit
        epoch
        seed
        schedule
        clock
        cpu
        cpuVendor
        cores
        mem
        ;
    };

  script = runCommand "in-rewind.sh" { } ''
    cp ${src}/nix/in-rewind.sh $out
  '';

  split = args: {
    machine = machineOf (removeAttrs args [ "layers" ]);
    layers = args.layers or [ ];
  };

  layersAttr =
    layers:
    lib.optionalAttrs (layers != [ ]) {
      rewindLayers = lib.concatMapStringsSep " " toString layers;
    };

  flagsOf =
    machine:
    lib.concatStringsSep " " [
      "--epoch ${toString machine.epoch}"
      "--seed ${toString machine.seed}"
      "--schedule ${toString machine.schedule}"
      "--cpu ${machine.cpu}"
      "--clock ${machine.clock}"
      "--cores ${toString machine.cores}"
      "--mem ${toString machine.mem}"
    ];
in
{
  inherit cpuVendors;

  /**
    Pack layers with Rewind VM for reuse between runs.

    # Type

    ```
    storeLayer :: String -> [ Path ] -> Derivation
    ```
  */
  storeLayer =
    name: rootPaths:
    runCommand name
      {
        closure = closureInfo { inherit rootPaths; };
      }
      ''
        ${lib.getExe rewindvm} layer --paths-from "$closure/store-paths" "$out"
      '';

  /**
    Build `drv` in Rewind VM. Needs Nix features `kvm` and `rewind-<vendor>`.

    # Type

    ```
    inRewind :: AttrSet -> Derivation -> Derivation
    ```

    # Inputs

    1\. The machine: `epoch` (required), `cpuVendor` (required), `seed`, `schedule`, `clock`, `cpu`, `cores`, `mem`, and `layers`.

    2\. The derivation. It cannot be a fixed-output derivation.

    # Example

    ```nix
    rewindvm.lib.inRewind { cpuVendor = "amd"; epoch = 1790985600; } hello
    ```
  */
  inRewind =
    args: drv:
    let
      inherit (split args) machine layers;

      # each store path `drv` names in one file
      inputs = writeText "${drv.name}-inputs" (builtins.toJSON drv.drvAttrs);
      closure = closureInfo { rootPaths = [ inputs ]; };
    in
    assert lib.assertMsg (!(drv.drvAttrs ? outputHash)) ''
      inRewind: ${drv.name} is a fixed-output derivation. Nix builds it with the network, and a build in Rewind has no network.
    '';
    lib.overrideDerivation drv (
      _:
      {
        builder = runtimeShell;
        args = [
          script
          (lib.getExe rewindvm)
          (lib.getExe jq)
          "${closure}/store-paths"
          "${inputs}"
          drv.drvAttrs.builder
        ]
        ++ (drv.drvAttrs.args or [ ]);

        requiredSystemFeatures = hostFeatures drv ++ [
          "kvm"
          "rewind-${machine.cpuVendor}"
        ];
        ${if uidRangeAsked drv then "rewindSandbox" else null} = uidRange;

        rewindFlags = "${flagsOf machine} --vendor ${machine.cpuVendor}";
        rewindRuntime = toString rewindvm;
      }
      // layersAttr layers
    );
}
