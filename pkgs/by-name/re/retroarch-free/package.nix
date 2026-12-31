{
  stdenv,
  lib,
  retroarch,
}:

# includes only cores for platform with free licenses
retroarch.withCores (
  cores:
  lib.filter (
    c: (c ? libretroCore) && (lib.meta.availableOn stdenv.hostPlatform c) && (!c.meta.unfree)
  ) (lib.attrValues cores)
)
