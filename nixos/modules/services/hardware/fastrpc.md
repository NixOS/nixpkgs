# Qualcomm FastRPC {#module-services-fastrpc}

```nix
{ pkgs, ... }:
let
  socPackage = pkgs.runCommand "soc-package" { nativeBuildInputs = [ pkgs._7zz ]; } ''
    7zz x -y ${./SOCPackage.exe} -o"$out"
  '';
in
{
  services.fastrpc = {
    enable = true;
    domains.cdsp = {
      payloadDirs = [ "${socPackage}/QualcommBSP/NPU/qcnspmcdm8480/CDSP" ];
      arch = "v81";
    };
  };

  users.users.alice.extraGroups = [ "fastrpc" ];
}
```

[FastRPC](https://github.com/qualcomm/fastrpc) lets applications use Qualcomm Hexagon digital signal processors (DSPs).
You need a kernel with FastRPC support and the DSP shells and libraries matching your board's firmware.

The example unpacks the SoC driver package that ASUS publishes for the Zenbook A16 (UX3607OA) and gives the user `alice` access to the non-secure devices.
The directory names differ between boards.
Point {option}`services.fastrpc.domains.cdsp.payloadDirs` to the directory that contains `fastrpc_shell_3`.

Each domain accepts several directories, so you can add the DSP libraries of an application next to those of the board.
Two directories of one domain must not contain the same file.

FastRPC selects its configuration by the model in the running device tree.
The `fastrpc-config` service reads the model at boot, so you do not have to set it.

If the kernel cannot report a DSP's architecture, set a fallback with the `arch` option of that domain.

Dynamic user process domains work without a system listener.
For boards that require a compute DSP listener, set {option}`services.fastrpc.domains.cdsp.listeners.root.enable`.
The listener starts when the corresponding device appears.
Audio and sensors have separate listeners and require board-specific setup.
