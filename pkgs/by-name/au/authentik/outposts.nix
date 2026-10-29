{
  callPackage,
  authentik,
  apiGoVendorHook ? authentik.apiGoVendorHook,
  vendorHash ? authentik.proxy.vendorHash,
  cargoHash ? authentik.worker.cargoHash,
}:
{
  ldap = callPackage ./ldap.nix { inherit apiGoVendorHook vendorHash; };
  proxy = callPackage ./proxy.nix { inherit cargoHash; };
  radius = callPackage ./radius.nix { inherit apiGoVendorHook vendorHash; };
}
