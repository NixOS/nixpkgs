# Qualcomm FastRPC {#module-services-fastrpc}

```nix
{ pkgs, ... }:
{
  services.fastrpc = {
    enable = true;
    boardPackage = pkgs.callPackage ./board-dsp.nix { };
  };

  users.users.alice.extraGroups = [ "fastrpc" ];
}
```

[FastRPC](https://github.com/qualcomm/fastrpc) lets applications use Qualcomm Hexagon digital signal processors (DSPs).
You need a kernel with FastRPC support and the DSP shells and libraries matching your board's firmware.

Supply a local package with one directory per DSP domain, for example `lib/dsp/cdsp/`.
The example uses the model from the device tree selected by {option}`hardware.deviceTree.name` and gives the user `alice` access to the non-secure devices.

If the bootloader selects the device tree, set {option}`services.fastrpc.machineName` to the exact model from `/proc/device-tree/model`.
Use {option}`services.fastrpc.extraDspPackages` to add application libraries to individual domains.

If the kernel cannot report a DSP's architecture, set a fallback for that domain.
For example, set `services.fastrpc.dspArch.cdsp = "v81";` for the compute DSP on Glymur.
The same option is available for `adsp`, `mdsp` and `sdsp`.

Dynamic user process domains work without a system listener.
For boards that require a compute DSP listener, set `services.fastrpc.rootDaemons = [ "cdsp" ];`.
The listener starts when the corresponding device appears.
Audio and sensors have separate options and require board-specific setup.
