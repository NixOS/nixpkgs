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
  version = "0-unstable-2026-11-30";
  __structuredAttrs = true;
  strictDeps = true;

  src = fetchgit {
    url = "https://git.openwrt.org/project/odhcpd.git";
    rev = "d81c530cac648d4b35c6b63c902cc8f9f94cc90b";
    hash = "sha256-JcKcnFGkTp7jDqafq6FBEpQqjyt+ZSsfJl6i9pFEgWY=";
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
