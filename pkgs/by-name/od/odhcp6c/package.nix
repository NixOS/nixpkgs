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
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0-unstable-2026-06-27";
=======
<<<<<<< HEAD
  version = "0-unstable-2026-06-27";
=======
  version = "0-unstable-2026-12-11";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0-unstable-2026-12-11";
=======
  version = "0-unstable-2026-06-27";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  __structuredAttrs = true;

  src = fetchgit {
    url = "https://git.openwrt.org/project/odhcp6c.git";
<<<<<<< HEAD
<<<<<<< HEAD
    rev = "10a52220aec9d45803518d8cc4d63e552484ed61";
    hash = "sha256-IDBbVWs017JcrApJ3s8fjEQghWCwrK1d+E6Wp5eHNX4=";
=======
<<<<<<< HEAD
    rev = "10a52220aec9d45803518d8cc4d63e552484ed61";
    hash = "sha256-IDBbVWs017JcrApJ3s8fjEQghWCwrK1d+E6Wp5eHNX4=";
=======
    rev = "3f071959ee2f03c5182ff84f35ae4f9a9843d74d";
    hash = "sha256-9P2jhJgQxVR3RM4AlsL1SJJU8zgcJGNLmluXOWhpYew=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    rev = "3f071959ee2f03c5182ff84f35ae4f9a9843d74d";
    hash = "sha256-9P2jhJgQxVR3RM4AlsL1SJJU8zgcJGNLmluXOWhpYew=";
=======
    rev = "10a52220aec9d45803518d8cc4d63e552484ed61";
    hash = "sha256-IDBbVWs017JcrApJ3s8fjEQghWCwrK1d+E6Wp5eHNX4=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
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
