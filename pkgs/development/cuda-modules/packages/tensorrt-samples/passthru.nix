{
  backendStdenv,
  fetchzip,
  finalAttrs,
  lib,
  python3,
  runCommand,
  stdenvNoCC,
  writeShellApplication,
}:
let
  older = lib.versionOlder finalAttrs.version;
  atLeast = lib.versionAtLeast finalAttrs.version;
in
{
  sample-data =
    let
      # Releases prior to 10.14.1 don't have any sample data available to them, so just use the 10.14.1 release's
      # sample data.
      sample-data_10_14_1 = {
        url = "https://github.com/NVIDIA/TensorRT/releases/download/v10.14/tensorrt_sample_data_20260128.zip";
        hash = "sha256-KSUKJsBaOSRHJKDp5SUzmfHNWlcEP1TwTgXja3nhVKI=";
      };

      sample-data_11_0_0 = {
        url = "https://github.com/NVIDIA/TensorRT/releases/download/v11.0/tensorrt_sample_data_20260602.zip";
        hash = "sha256-4SFzdg1fQS/ot1AtF5VsECjgxCGrV9E62S1B7/1g5c4=";
        stripRoot = false;
      };
    in
    fetchzip (
      if older "10.14.1" then
        sample-data_10_14_1
      else
        lib.getAttr finalAttrs.version {
          "10.14.1" = sample-data_10_14_1;
          "10.16.1" = sample-data_10_14_1; # Release 10.16 is missing sample data
          "11.0.0" = sample-data_11_0_0;
          "11.1.0" = sample-data_11_0_0;
          "11.3.0" = sample-data_11_0_0;
          "11.4.0" = sample-data_11_0_0;
          "11.4.1" = sample-data_11_0_0;
          "11.5.0" = sample-data_11_0_0;
          "11.5.1" = sample-data_11_0_0; # Releases 11.1 through 11.5 are missing sample data
        }
    );

  mkTester =
    name: cmdArgs:
    writeShellApplication {
      name = finalAttrs.name + "-tester-" + name;
      runtimeInputs = [ finalAttrs.finalPackage ];
      text = ''
        ${lib.toShellVar "cmdArgs" cmdArgs}
        echo "running ''${cmdArgs[*]@Q}"
        "''${cmdArgs[@]}"
      '';
    };

  # TODO(@connorbaker): Add tests for trtexec.
  testers =
    let
      mkTesters = lib.flip import {
        inherit (finalAttrs.passthru) mkTester sample-data;
        inherit
          atLeast
          backendStdenv
          finalAttrs
          lib
          older
          python3
          runCommand
          ;
      };
    in
    # Filter out sets of testers which are completely empty (not available on this architecture, this version, etc.).
    lib.filterAttrs (_: attrs: attrs != { }) (
      # Construct all the testers from the filesystem.
      lib.packagesFromDirectoryRecursive {
        callPackage = path: _: mkTesters path;
        directory = ./testers;
      }
    );

  # Wrap each of the derivations in testers in a runCommand.
  tests = lib.mapAttrsRecursiveCond (as: !(lib.isDerivation as)) (
    path: drv:
    runCommand (lib.replaceString "-tester-" "-test-" drv.name)
      {
        nativeBuildInputs = [ drv ];
        requiredSystemFeatures = [ "cuda" ];
      }
      ''
        set -euo pipefail
        mkdir -p "$out"
        "${lib.getExe drv}" | tee -a "$out/test.log" || {
          nixErrorLog "command failed with exit code $?"
          exit 1
        }
      ''
  ) finalAttrs.passthru.testers;
}
