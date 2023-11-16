{ pkgs, lib, ... }:
let
  makeBiosBin =
    pkg:
    pkgs.runCommand "bios-coreboot.rom" { } ''
      mkdir $out
      cp ${pkg}/coreboot.rom $out/bios.bin
    '';
  biosBin = makeBiosBin pkgs.corebootNixosTestROM;
in
{
  name = "coreboot";

  meta.maintainers = [ lib.maintainers.sorki ];

  nodes.machine =
    { ... }:
    {
      virtualisation.bios = biosBin;
      virtualisation.useBootLoader = true;
      virtualisation.useBIOSBoot = true;
      virtualisation.qemu.diskInterface = "ide";
    };

  testScript = ''
    start_all()
    machine.wait_for_unit("multi-user.target")
  '';
}
