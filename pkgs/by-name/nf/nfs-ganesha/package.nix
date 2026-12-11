{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  pkg-config,
  sphinx,
  krb5,
  xfsprogs,
  btrfs-progs,
  jemalloc,
  libcap,
  ntirpc,
  liburcu,
  bison,
  flex,
  nfs-utils,
  acl,
  prometheus-cpp-lite,
  useCeph ? false,
  ceph,
  useDbus ? true,
  dbus,
  rdma-core,
  openssl,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "nfs-ganesha";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "15.13"; # nixpkgs-update: no auto update
=======
<<<<<<< HEAD
  version = "15.13"; # nixpkgs-update: no auto update
=======
  version = "15.14"; # nixpkgs-update: no auto update
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "15.14"; # nixpkgs-update: no auto update
=======
  version = "15.13"; # nixpkgs-update: no auto update
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  outputs = [
    "out"
    "man"
  ];

  src = fetchFromGitHub {
    owner = "nfs-ganesha";
    repo = "nfs-ganesha";
    tag = "V${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-aQHOfbvCEycHBoPh7gcJ4pTX70DRhRR1PiG/RB97+7s=";
=======
<<<<<<< HEAD
    hash = "sha256-aQHOfbvCEycHBoPh7gcJ4pTX70DRhRR1PiG/RB97+7s=";
=======
    hash = "sha256-EpSqWEpfBWz7/kClt6z5c7w06YtR2fKhljX7iYT3zDA=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-EpSqWEpfBWz7/kClt6z5c7w06YtR2fKhljX7iYT3zDA=";
=======
    hash = "sha256-aQHOfbvCEycHBoPh7gcJ4pTX70DRhRR1PiG/RB97+7s=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    fetchSubmodules = true;
  };

  patches = lib.optional useDbus ./allow-bypassing-dbus-pkg-config-test.patch;

  preConfigure = "cd src";

  env.NIX_CFLAGS_COMPILE = "-Wno-redundant-move";

  cmakeFlags = [
    "-DUSE_SYSTEM_NTIRPC=ON"
    "-DSYSSTATEDIR=/var"
    "-DENABLE_VFS_POSIX_ACL=ON"
    "-DUSE_ACL_MAPPING=ON"
    "-DCMAKE_BUILD_WITH_INSTALL_RPATH=ON"
    "-DUSE_MAN_PAGE=ON"
    "-DUSE_MONITORING=ON"
    "-DUSE_NFS_RDMA=ON"
    "-DUSE_TLS=ON"
    "-DUSE_QOS=ON"
  ]
  ++ lib.optionals useCeph [
    "-DUSE_RADOS_RECOV=ON"
    "-DRADOS_URLS=ON"
    "-DUSE_FSAL_CEPH=ON"
    "-DUSE_FSAL_RGW=ON"
  ]
  ++ lib.optionals useDbus [
    "-DUSE_DBUS=ON"
    "-DDBUS_NO_PKGCONFIG=ON"
    "-DDBUS_LIBRARY_DIRS=${lib.getLib dbus}/lib"
    "-DDBUS_INCLUDE_DIRS=${lib.getDev dbus}/include/dbus-1.0\\;${lib.getLib dbus}/lib/dbus-1.0/include"
    "-DDBUS_LIBRARIES=dbus-1"
  ];

  nativeBuildInputs = [
    cmake
    pkg-config
    bison
    flex
    sphinx
  ]
  ++ lib.optional useDbus dbus;

  buildInputs = [
    acl
    krb5
    xfsprogs
    btrfs-progs
    jemalloc
    dbus.lib
    libcap
    ntirpc
    liburcu
    nfs-utils
    prometheus-cpp-lite
    rdma-core
    openssl
  ]
  ++ lib.optional useCeph ceph;

  postFixup = ''
    patchelf --add-rpath $out/lib $out/bin/ganesha.nfsd
    patchelf --add-rpath $out/lib $out/lib/libganesha_nfsd.so
  ''
  + lib.optionalString useCeph ''
    patchelf --add-rpath $out/lib $out/bin/ganesha-rados-grace
    patchelf --add-rpath $out/lib $out/lib/libganesha_rados_recov.so
    patchelf --add-rpath $out/lib $out/lib/libganesha_rados_urls.so
  '';

  postInstall = lib.optionalString useDbus ''
    # Policy for D-Bus statistics interface
    install -Dm644 $src/src/scripts/ganeshactl/org.ganesha.nfsd.conf $out/etc/dbus-1/system.d/org.ganesha.nfsd.conf
  '';

  meta = {
    description = "NFS server that runs in user space";
    homepage = "https://github.com/nfs-ganesha/nfs-ganesha/wiki";
    maintainers = [ lib.maintainers.markuskowa ];
    platforms = lib.platforms.linux;
    license = lib.licenses.lgpl3Plus;
    mainProgram = "ganesha.nfsd";
  };
})
