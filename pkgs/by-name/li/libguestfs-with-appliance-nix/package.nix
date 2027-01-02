{
  lib,
  libguestfs,
  libguestfs-appliance-nix,
  qemu_kvm,
}:

(libguestfs.override {
  appliance = libguestfs-appliance-nix;
  # use qemu_kvm instead of full qemu since the appliance is host-arch only
  qemu = qemu_kvm;
}).overrideAttrs
  (prevAttrs: {
    meta = prevAttrs.meta // {
      maintainers = with lib.maintainers; [ malte-v ];
    };
  })
