{
  # Nix helpers
  fetchFromGitLab,
  lib,
  nixosTests,
  replaceVars,
  runtimeShell,
  stdenv,
  writeScript,
  writeShellApplication,

  # Build and runtime dependencies
  bash,
  bash-completion,
  curl,
  docutils,
  gettext,
  glib,
  gnutls,
  json_c,
  libiscsi,
  libpcap,
  libssh2,
  libtasn1,
  libxml2,
  libxslt,
  makeWrapper,
  meson,
  ninja,
  openiscsi,
  perl,
  pkg-config,
  python3,
  readline,
  rpcsvc-proto,

  # Build and runtime dependencies, Linux
  acl ? null,
  attr ? null,
  audit ? null,
  ceph,
  fuse3 ? null,
  glusterfs,
  libapparmor ? null,
  libcap_ng ? null,
  libnl ? null,
  libpciaccess ? null,
  libtirpc ? null,
  lvm2 ? null,
  numactl ? null,
  parted ? null,
  systemd ? null,
  util-linux ? null,
  xen,
  zfs,

  # Build and runtime dependencies, Darwin
  darwin,
  libiconv,

  # Runtime dependencies
  dnsmasq,

  # Runtime dependencies, Linux
  coreutils,
  dmidecode ? null,
  iproute2,
  iptables,
  kmod ? null,
  nftables,
  numad ? null,
  openssh,
  passt,
  pmutils,
  polkit,

  # Runtime dependencies, Darwin
  qemu,

  # Passthru tests
  testers,

  # Options
  enableCeph ? false,
  enableGlusterfs ? false,
  enableIscsi ? false,
  enableXen ? stdenv.hostPlatform.isLinux && stdenv.hostPlatform.isx86_64,
  enableZfs ? stdenv.hostPlatform.isLinux,
}:

let
  inherit (stdenv.hostPlatform) isDarwin isLinux isx86_64;
  binPath = lib.makeBinPath (
    [
      dnsmasq
    ]
    ++ lib.optionals isLinux [
      dmidecode
      dnsmasq
      iproute2
      iptables
      kmod
      lvm2
      nftables
      numactl
      numad
      openssh
      passt
      pmutils
      systemd
      util-linux
    ]
    ++ lib.optionals enableIscsi [
      libiscsi
      openiscsi
    ]
    ++ lib.optionals enableZfs [
      zfs
    ]
  );
in

assert enableXen -> isLinux && isx86_64;
assert enableCeph -> isLinux;
assert enableGlusterfs -> isLinux;
assert enableZfs -> isLinux;

stdenv.mkDerivation (finalAttrs: {
  pname = "libvirt";
  # if you update, also bump <nixpkgs/pkgs/development/python-modules/libvirt/default.nix> and SysVirt in <nixpkgs/pkgs/top-level/perl-packages.nix>
  version = "12.8.0";

  src = fetchFromGitLab {
    owner = "libvirt";
    repo = "libvirt";
    tag = "v${finalAttrs.version}";
    fetchSubmodules = true;
    hash = "sha256-eN03AyrtLp0+vhqwzpHOyY6MeHOU3J0SNGM+MN2w4eI=";
  };

  patches = [
    ./0001-meson-patch-in-an-install-prefix-for-building-on-nix.patch
  ]
  ++ lib.optionals enableZfs [
    (replaceVars ./0002-substitute-zfs-and-zpool-commands.patch {
      zfs = "${zfs}/bin/zfs";
      zpool = "${zfs}/bin/zpool";
    })
  ];

  # remove some broken tests
  postPatch = ''
    sed -i '/commandtest/d' tests/meson.build
    sed -i '/virnetsockettest/d' tests/meson.build
    # delete only the first occurrence of this
    sed -i '0,/qemuxmlconftest/{/qemuxmlconftest/d;}' tests/meson.build

  ''
  + lib.optionalString isLinux ''
    sed -i 's,define PARTED "parted",define PARTED "${parted}/bin/parted",' \
      src/storage/storage_backend_disk.c \
      src/storage/storage_util.c
  ''
  + lib.optionalString isDarwin ''
    # Darwin doesn’t support -fsemantic-interposition, but the problem doesn’t seem to affect Mach-O.
    # See https://gitlab.com/libvirt/libvirt/-/merge_requests/235
    sed -i "s/not supported_cc_flags.contains('-fsemantic-interposition')/false/" meson.build
    sed -i '/qemucapabilitiestest/d' tests/meson.build
    sed -i '/qemufirmwaretest/d' tests/meson.build
    sed -i '/qemuhotplugtest/d' tests/meson.build
    sed -i '/qemuvhostusertest/d' tests/meson.build
    sed -i '/qemuxml2xmltest/d' tests/meson.build
    sed -i '/domaincapstest/d' tests/meson.build
    # virshtest frequently times out on Darwin
    substituteInPlace tests/meson.build \
      --replace-fail "data.get('timeout', 30)" "data.get('timeout', 120)"
  ''
  + lib.optionalString enableXen ''
    # Has various hardcoded paths that don't exist outside of a Xen dom0.
    sed -i '/libxlxml2domconfigtest/d' tests/meson.build
    substituteInPlace src/libxl/libxl_capabilities.h \
     --replace-fail /usr/lib/xen ${xen}/libexec/xen
  ''
  + lib.optionalString isLinux (
    let
      script = writeShellApplication {
        name = "virt-secret-init-encryption-sh";
        runtimeInputs = [
          coreutils
          systemd
        ];
        text = ''exec ${runtimeShell} "$@"'';
      };
    in
    ''
      substituteInPlace src/secret/virt-secret-init-encryption.service.in \
        --replace-fail /usr/bin/sh ${lib.getExe script}
    ''
  );

  strictDeps = true;

  nativeBuildInputs = [
    meson
    docutils
    libxml2 # for xmllint
    libxslt # for xsltproc
    gettext
    makeWrapper
    ninja
    pkg-config
    perl
  ]
  ++ lib.optional (!isDarwin) rpcsvc-proto
  # NOTE: needed for rpcgen
  ++ lib.optional isDarwin darwin.developer_cmds;

  buildInputs = [
    bash
    bash-completion
    curl
    glib
    gnutls
    libpcap
    libssh2
    libtasn1
    libxml2
    python3
    readline
    json_c
  ]
  ++ lib.optionals isLinux [
    acl
    attr
    audit
    fuse3
    libapparmor
    libcap_ng
    libnl
    libpciaccess
    libtirpc
    lvm2
    numactl
    parted
    systemd
    util-linux
  ]
  ++ lib.optionals isDarwin [ libiconv ]
  ++ lib.optionals enableCeph [ ceph ]
  ++ lib.optionals enableGlusterfs [ glusterfs ]
  ++ lib.optionals enableIscsi [
    libiscsi
    openiscsi
  ]
  ++ lib.optionals enableXen [ xen ]
  ++ lib.optionals enableZfs [ zfs ];

  preConfigure =
    let
      overrides = {
        QEMU_BRIDGE_HELPER = "/run/wrappers/bin/qemu-bridge-helper";
        QEMU_PR_HELPER = "/run/libvirt/nix-helpers/qemu-pr-helper";
      };

      patchBuilder = var: value: ''
        sed -i meson.build -e "s|conf.set_quoted('${var}',.*|conf.set_quoted('${var}','${value}')|"
      '';
    in
    ''
      PATH="${binPath}:$PATH"
      # the path to qemu-kvm will be stored in VM's .xml and .save files
      # do not use "''${qemu_kvm}/bin/qemu-kvm" to avoid bound VMs to particular qemu derivations
      substituteInPlace src/lxc/lxc_conf.c \
        --replace-fail 'lxc_path,' '"/run/libvirt/nix-emulators/libvirt_lxc",'

      substituteInPlace build-aux/meson.build \
        --replace-fail "gsed" "sed" \
        --replace-fail "gmake" "make" \
        --replace-fail "ggrep" "grep"

      substituteInPlace src/util/virpci.c \
         --replace-fail '/lib/modules' '${
           if isLinux then "/run/booted-system/kernel-modules" else ""
         }/lib/modules'

      patchShebangs .
    ''
    + (lib.concatStringsSep "\n" (lib.mapAttrsToList patchBuilder overrides));

  mesonAutoFeatures = "disabled";

  mesonFlags =
    let
      driverEnable = name: lib.mesonEnable "driver_${name}";
      storageEnable = name: lib.mesonEnable "storage_${name}";
    in
    [
      "--sysconfdir=/var/lib"
      (lib.mesonOption "install_prefix" (placeholder "out"))
      (lib.mesonOption "localstatedir" "/var")
      (lib.mesonOption "runstatedir" (if isDarwin then "/var/run" else "/run"))
      (lib.mesonOption "sshconfdir" "/etc/ssh/ssh_config.d")

      (lib.mesonOption "init_script" (if isDarwin then "none" else "systemd"))
      (lib.mesonOption "qemu_datadir" (lib.optionalString isDarwin "${qemu}/share/qemu"))

      (lib.mesonEnable "apparmor" isLinux)
      (lib.mesonEnable "attr" isLinux)
      (lib.mesonEnable "audit" isLinux)
      (lib.mesonEnable "bash_completion" true)
      (lib.mesonEnable "blkid" isLinux)
      (lib.mesonEnable "capng" isLinux)
      (lib.mesonEnable "curl" true)
      (lib.mesonEnable "docs" true)
      (lib.mesonEnable "expensive_tests" true)
      (lib.mesonEnable "firewalld" isLinux)
      (lib.mesonEnable "firewalld_zone" isLinux)
      (lib.mesonEnable "fuse" isLinux)
      (lib.mesonEnable "glusterfs" enableGlusterfs)
      (lib.mesonEnable "host_validate" true)
      (lib.mesonEnable "libiscsi" enableIscsi)
      (lib.mesonEnable "libnl" isLinux)
      (lib.mesonEnable "libpcap" true)
      (lib.mesonEnable "libssh2" true)
      (lib.mesonEnable "login_shell" isLinux)
      (lib.mesonEnable "nss" (isLinux && !stdenv.hostPlatform.isMusl))
      (lib.mesonEnable "numactl" isLinux)
      (lib.mesonEnable "numad" isLinux)
      (lib.mesonEnable "pciaccess" isLinux)
      (lib.mesonEnable "polkit" isLinux)
      (lib.mesonEnable "readline" true)
      (lib.mesonEnable "secdriver_apparmor" isLinux)
      (lib.mesonEnable "ssh_proxy" isLinux)
      (lib.mesonEnable "tests" true)
      (lib.mesonEnable "udev" isLinux)
      (lib.mesonEnable "json_c" true)
      (lib.mesonEnable "libvirtd" true)

      (driverEnable "ch" (isLinux && (stdenv.hostPlatform.isx86_64 || stdenv.hostPlatform.isAarch64)))
      (driverEnable "esx" true)
      (driverEnable "interface" isLinux)
      (driverEnable "libvirtd" true)
      (driverEnable "libxl" enableXen)
      (driverEnable "lxc" isLinux)
      (driverEnable "network" true)
      (driverEnable "openvz" isLinux)
      (driverEnable "qemu" true)
      (driverEnable "remote" true)
      (driverEnable "secrets" true)
      (driverEnable "test" true)
      (driverEnable "vbox" true)
      (driverEnable "vmware" true)

      (storageEnable "dir" true)
      (storageEnable "disk" isLinux)
      (storageEnable "fs" isLinux)
      (storageEnable "gluster" enableGlusterfs)
      (storageEnable "iscsi" enableIscsi)
      (storageEnable "iscsi_direct" enableIscsi)
      (storageEnable "lvm" isLinux)
      (storageEnable "mpath" isLinux)
      (storageEnable "rbd" enableCeph)
      (storageEnable "scsi" true)
      (storageEnable "vstorage" isLinux)
      (storageEnable "zfs" enableZfs)
    ];

  doCheck = true;

  postInstall = ''
    substituteInPlace $out/bin/virt-xml-validate \
      --replace xmllint ${libxml2}/bin/xmllint

    # Enable to set some options from the corresponding NixOS module (or other
    # places) via environment variables.
    substituteInPlace $out/libexec/libvirt-guests.sh \
      --replace 'ON_BOOT="start"'       'ON_BOOT=''${ON_BOOT:-start}' \
      --replace 'ON_SHUTDOWN="suspend"' 'ON_SHUTDOWN=''${ON_SHUTDOWN:-suspend}' \
      --replace 'PARALLEL_SHUTDOWN=0'   'PARALLEL_SHUTDOWN=''${PARALLEL_SHUTDOWN:-0}' \
      --replace 'SHUTDOWN_TIMEOUT=300'  'SHUTDOWN_TIMEOUT=''${SHUTDOWN_TIMEOUT:-300}' \
      --replace 'START_DELAY=0'         'START_DELAY=''${START_DELAY:-0}' \
      --replace "$out/bin"              '${gettext}/bin' \
      --replace 'lock/subsys'           'lock' \
      --replace 'gettext.sh'            'gettext.sh
    # Added in nixpkgs:
    gettext() { "${gettext}/bin/gettext" "$@"; }
    '
  ''
  + lib.optionalString isLinux ''
    for f in $out/lib/systemd/system/*.service ; do
      substituteInPlace $f --replace /bin/kill ${coreutils}/bin/kill
    done
    rm $out/lib/systemd/system/{virtlockd,virtlogd}.*
    wrapProgram $out/sbin/libvirtd \
      --prefix PATH : /run/libvirt/nix-emulators:${binPath}
  '';

  passthru.updateScript = writeScript "update-libvirt" ''
    #!/usr/bin/env nix-shell
    #!nix-shell -i bash -p curl jq common-updater-scripts

    set -eu -o pipefail

    libvirtVersion=$(curl https://gitlab.com/api/v4/projects/192693/repository/tags | jq -r '.[].name|select(. | contains("rc") | not)' | head -n1 | sed "s/v//g")
    sysvirtVersion=$(curl https://gitlab.com/api/v4/projects/192677/repository/tags | jq -r '.[].name|select(. | contains("rc") | not)' | head -n1 | sed "s/v//g")
    update-source-version libvirt "$libvirtVersion"
    update-source-version python3Packages.libvirt-python "$libvirtVersion"
    update-source-version perlPackages.SysVirt "$sysvirtVersion" --file="pkgs/top-level/perl-packages.nix"
  '';

  passthru.tests = {
    libvirtd = nixosTests.libvirtd;
    pkg-config = testers.hasPkgConfigModules {
      package = finalAttrs.finalPackage;
    };
  };

  __structuredAttrs = true;

  meta = {
    description = "Toolkit to interact with the virtualization capabilities of recent versions of Linux and other OSes";
    homepage = "https://libvirt.org/";
    changelog = "https://gitlab.com/libvirt/libvirt/-/raw/v${finalAttrs.version}/NEWS.rst";
    license = lib.licenses.lgpl2Plus;
    platforms = lib.platforms.unix;
    maintainers = with lib.maintainers; [
      fpletz
      lovesegfault
      phip1611
    ];
    pkgConfigModules = [
      "libvirt"
      "libvirt-admin"
      "libvirt-lxc"
      "libvirt-qemu"
    ];
  };
})
