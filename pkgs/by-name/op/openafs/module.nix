{
  lib,
  stdenv,
  fetchurl,
  fetchpatch,
  which,
  autoconf,
  automake,
  flex,
  bison,
  kernel,
  perl,
  libtool_2,
  libkrb5,
  nixosTests,
}:

let
  inherit (import ./srcs.nix { inherit fetchurl; }) src version;

  modDestDir = "$out/lib/modules/${kernel.modDirVersion}/extra/openafs";
  kernelBuildDir = "${kernel.dev}/lib/modules/${kernel.modDirVersion}/build";

in
stdenv.mkDerivation {
  pname = "openafs";
  version = "${version}-${kernel.modDirVersion}";
  inherit src;

  patches = [
    # linux: Use const struct mnt_idmap for inode_ops
    (fetchpatch {
      url = "https://gerrit.openafs.org/changes/17320/revisions/b8f9432457b74501689bad5f9f41b68ad7372ac2/patch";
      decode = "base64 -d";
      hash = "sha256-5qlJoFmqwS497Fk5/2PJbL+BVrjAOBHsn9jlKPEV4OI=";
    })
  ];

  __structuredAttrs = true;
  strictDeps = true;

  nativeBuildInputs = [
    autoconf
    automake
    flex
    libtool_2
    perl
    which
    bison
  ]
  ++ kernel.moduleBuildDependencies;

  buildInputs = [ libkrb5 ];

  hardeningDisable = [ "pic" ];

  configureFlags = [
    "--with-linux-kernel-build=${kernelBuildDir}"
    "--sysconfdir=/etc"
    "--localstatedir=/var"
    "--with-gssapi"
  ];

  buildFlags = [
    "V=1"
    "only_libafs"
  ];

  preConfigure = ''
    patchShebangs .
    ./regen.sh -q
  '';

  installPhase = ''
    mkdir -p ${modDestDir}
    cp src/libafs/MODLOAD-*/libafs-${kernel.modDirVersion}.* ${modDestDir}/libafs.ko
    xz -f ${modDestDir}/libafs.ko
  '';

  passthru.tests = { inherit (nixosTests) openafs; };

  meta = {
    description = "Open AFS client kernel module";
    homepage = "https://www.openafs.org";
    changelog = "https://www.openafs.org/dl/openafs/${version}/ChangeLog";
    license = lib.licenses.ipl10;
    platforms = lib.platforms.linux;
    maintainers = [
      lib.maintainers.andersk
      lib.maintainers.spacefrogg
    ];
  };
}
