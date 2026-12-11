{
  lib,
  stdenv,
  fetchgit,
  cmake,
  json_c,
  libnl-tiny,
  libubox,
  ubus,
  uci,
  nixosTests,
  unstableGitUpdater,
  withDhcpv4 ? true,
  withUbus ? false,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "odhcpd";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0-unstable-2026-11-30";
=======
<<<<<<< HEAD
  version = "0-unstable-2026-11-30";
=======
  version = "0-unstable-2026-12-06";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0-unstable-2026-12-06";
=======
  version = "0-unstable-2026-11-30";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  __structuredAttrs = true;
  strictDeps = true;

  src = fetchgit {
    url = "https://git.openwrt.org/project/odhcpd.git";
<<<<<<< HEAD
<<<<<<< HEAD
    rev = "d81c530cac648d4b35c6b63c902cc8f9f94cc90b";
    hash = "sha256-JcKcnFGkTp7jDqafq6FBEpQqjyt+ZSsfJl6i9pFEgWY=";
=======
<<<<<<< HEAD
    rev = "d81c530cac648d4b35c6b63c902cc8f9f94cc90b";
    hash = "sha256-JcKcnFGkTp7jDqafq6FBEpQqjyt+ZSsfJl6i9pFEgWY=";
=======
    rev = "2ff11d6b41d2bd53e6d5a2336694438e9b0e33a0";
    hash = "sha256-gVc4J/ZGZYR8Qhf1HgKXB8Ji1m7Kp+/8iy7pP1lWHDg=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    rev = "2ff11d6b41d2bd53e6d5a2336694438e9b0e33a0";
    hash = "sha256-gVc4J/ZGZYR8Qhf1HgKXB8Ji1m7Kp+/8iy7pP1lWHDg=";
=======
    rev = "d81c530cac648d4b35c6b63c902cc8f9f94cc90b";
    hash = "sha256-JcKcnFGkTp7jDqafq6FBEpQqjyt+ZSsfJl6i9pFEgWY=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  nativeBuildInputs = [ cmake ];

  buildInputs = [
    json_c
    libnl-tiny
    libubox
    uci
  ]
  ++ lib.optional withUbus ubus;

  cmakeFlags = [
    (lib.cmakeBool "UBUS" withUbus)
    (lib.cmakeBool "DHCPV4_SUPPORT" withDhcpv4)
  ];

  passthru = {
    tests = nixosTests.odhcpd;
    updateScript = unstableGitUpdater { };
  };

  meta = {
    description = "Embedded DHCP, DHCPv6 and router advertisement server for OpenWrt";
    homepage = "https://openwrt.org/docs/techref/odhcpd";
    license = lib.licenses.gpl2Only;
    maintainers = with lib.maintainers; [ savyajha ];
    platforms = lib.platforms.linux;
    mainProgram = "odhcpd";
  };
})
