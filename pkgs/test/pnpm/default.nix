{
  callPackage,
  lib,
  opencloud,
  pnpm_11,
  pnpm_12,
}:

{
  pnpm-empty-lockfile = callPackage ./pnpm-empty-lockfile { };
  pnpm-fixup-state-db = callPackage ./pnpm-fixup-state-db { };
  pnpm-workspaces = lib.recurseIntoAttrs (callPackage ./pnpm-workspaces { });
  pnpm_11_v4 = callPackage ./integration/default.nix {
    pnpm = pnpm_11;
    fetcherVersion = 4;
    enableGlobalVirtualStore = false;
    pnpmDepsHash = "sha256-T++Ns/qdRhZ4hko1OBjHYbpgJOJB6wyiXbDZPesjVnc=";
  };
  pnpm_12_v4 = callPackage ./integration/default.nix {
    pnpm = pnpm_12;
    fetcherVersion = 4;
    enableGlobalVirtualStore = false;
    pnpmDepsHash = "sha256-V4zcgJwSbwSat6SGFraiHJLwnsbhuxKJf3jQMtgjrMo=";
  };
  pnpm_12_v5 = callPackage ./integration/default.nix {
    pnpm = pnpm_12;
    fetcherVersion = 5;
    enableGlobalVirtualStore = false;
    pnpmDepsHash = "sha256-hekxYt6bidKGjALevDO27l1WAaE1zzF9xm91Vmafs4s=";
  };
  pnpm_12_v5_gvs = callPackage ./integration/default.nix {
    pnpm = pnpm_12;
    fetcherVersion = 5;
    enableGlobalVirtualStore = true;
    pnpmDepsHash = "sha256-hekxYt6bidKGjALevDO27l1WAaE1zzF9xm91Vmafs4s=";
  };

  # pnpm reverse dependencies that don't have a top-level package
  opencloud = lib.recurseIntoAttrs {
    inherit (opencloud.passthru) web idp-web;
  };

  cache-simple = callPackage ./cache-simple { };
}
