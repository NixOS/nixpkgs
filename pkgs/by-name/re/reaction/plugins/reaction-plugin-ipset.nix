{
  ipset,
  llvmPackages_21,
  pkg-config,
  rustPlatform,
  reaction,
  ...
}:
let
  # bindgen 0.70.1 fails with libclang >= 22 (generates 1-byte opaque structs)
  llvmPackages = llvmPackages_21;
in
reaction.mkReactionPlugin "reaction-plugin-ipset" {
  buildInputs = [ ipset ];
  nativeBuildInputs = [
    (rustPlatform.bindgenHook.override { clang = llvmPackages.clang; })
    pkg-config
  ];
}
