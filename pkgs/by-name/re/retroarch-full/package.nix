{
  stdenv,
  lib,
  retroarch,
}:

# includes all cores for platform (including ones with non-free licenses)
retroarch.withCores (
  cores:
  lib.filter (c: (c ? libretroCore) && (lib.meta.availableOn stdenv.hostPlatform c)) (
    lib.attrValues cores
  )
)
