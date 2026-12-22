{
  lib,
  testers,
  fetchFromCodeberg,
  fetchFromGitHub,
  fetchFromTangled,
  zig_0_14,
  zig_0_15,
  zig_0_16,
  zig_0_17,
}:

let
  testFetchDeps = zig: testers.invalidateFetcherByDrvHash zig.fetchDeps;
in

lib.recurseIntoAttrs {
  zig_0_14 = testFetchDeps zig_0_14 {
    pname = "zls";
    version = "0.14.0";
    src = fetchFromGitHub {
      owner = "zigtools";
      repo = "zls";
      tag = "0.14.0";
      fetchSubmodules = true;
      hash = "sha256-A5Mn+mfIefOsX+eNBRHrDVkqFDVrD3iXDNsUL4TPhKo=";
    };
    hash = "sha256-5ub+AA2PYuHrzPfouii/zfuFmQfn6mlMw4yOUDCw3zI=";
  };

  zig_0_15 = testFetchDeps zig_0_15 {
    pname = "lsr";
    version = "1.0.0-unstable-2026-05-25";
    src = fetchFromTangled {
      did = "did:plc:7sufqp5jkgsrtsit7gd5wpo2";
      rev = "99d15e5be3301e14f35d1e88c3fd0b1b47f1d988";
      hash = "sha256-9lBum5o9DI5HmkdjmueSbWuL9zfStSNMDOj28Jn917M=";
    };
    hash = "sha256-MehrWdJJof0XhABqLZ+teOeVOu/MfzvPsoQfQ0z6rp8=";
  };

  # fetchAll = true;
  zig_0_16 = testFetchDeps zig_0_16 {
    pname = "gameconf";
    version = "1.0.0";
    src = fetchFromCodeberg {
      owner = "JeppeUseNixos";
      repo = "gameconf";
      tag = "v1.0.0";
      hash = "sha256-6K4s1dy9+kcw1SfduCsxYByK7buXa6cVDX/Xu9Dhifs=";
    };
    fetchAll = true;
    hash = "sha256-Rem8TXZz/UFgqqN8D+3SeTgBc5XFdhTIwpoVy+mJHOQ=";
  };

  zig_0_17 = testFetchDeps zig_0_17 {
    pname = "ztags";
    version = "1.0.3";
    src = fetchFromCodeberg {
      owner = "gpanders";
      repo = "ztags";
      tag = "v1.0.3";
      hash = "sha256-HA42tqP7pPPkAXioz2xMW/02YY+w/9t8d6wYAIeAA+o=";
    };
    hash = "sha256-hq4l2fYQSdC98/uMsUOpPPGXJH6Y4uZ5ahlhtF6Sgtw=";
  };
}
