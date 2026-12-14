{ lib, ... }:
let
  removalReason = "Facter no longer sets `networking.interfaces.<name>.useDHCP` for the interfaces in its report, so DHCP follows `networking.useDHCP` as on systems without Facter. To enable DHCP on specific interfaces, set `networking.interfaces.<name>.useDHCP` to `true`.";
in
{
  imports = [
    ./initrd.nix
    ./intel.nix
    (lib.mkRemovedOptionModule [
      "hardware"
      "facter"
      "detected"
      "dhcp"
      "enable"
    ] removalReason)
    (lib.mkRemovedOptionModule [
      "hardware"
      "facter"
      "detected"
      "dhcp"
      "interfaces"
    ] removalReason)
  ];
}
