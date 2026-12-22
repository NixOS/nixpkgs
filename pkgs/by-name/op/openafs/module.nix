{
  lib,
  stdenv,
  fetchurl,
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
  kmodigest,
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
    kmodigest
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
    kmodigest ${modDestDir}/libafs.ko
    xz ${modDestDir}/libafs.ko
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
