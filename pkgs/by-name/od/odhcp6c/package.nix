{
  lib,
  stdenv,
  fetchgit,
  cmake,
  libubox,
  unstableGitUpdater,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "odhcp6c";
  version = "0-unstable-2026-12-11";
  __structuredAttrs = true;

  src = fetchgit {
    url = "https://git.openwrt.org/project/odhcp6c.git";
    rev = "3f071959ee2f03c5182ff84f35ae4f9a9843d74d";
    hash = "sha256-9P2jhJgQxVR3RM4AlsL1SJJU8zgcJGNLmluXOWhpYew=";
  };

  # fix build w/ glibc-2.44
  env.NIX_CFLAGS_COMPILE = "-Wno-error=discarded-qualifiers";

  nativeBuildInputs = [ cmake ];
  buildInputs = [ libubox ];

  cmakeFlags = [
    "-DCMAKE_INSTALL_PREFIX=${placeholder "out"}"
  ];

  passthru.updateScript = unstableGitUpdater { };

  meta = {
    description = "Embedded DHCPv6-client for OpenWrt";
    homepage = "https://openwrt.org/packages/pkgdata/odhcp6c";
    license = lib.licenses.gpl2Only;
    maintainers = with lib.maintainers; [ felbinger ];
    platforms = lib.platforms.linux;
    mainProgram = "odhcp6c";
  };
})
