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
  version = "0-unstable-2026-12-06";
  __structuredAttrs = true;
  strictDeps = true;

  src = fetchgit {
    url = "https://git.openwrt.org/project/odhcpd.git";
    rev = "2ff11d6b41d2bd53e6d5a2336694438e9b0e33a0";
    hash = "sha256-gVc4J/ZGZYR8Qhf1HgKXB8Ji1m7Kp+/8iy7pP1lWHDg=";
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
