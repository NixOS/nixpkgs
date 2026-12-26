{
  stdenv,
  nixosTests,
  acl,
  attr,
  autoconf,
  automake,
  pkg-config,
  bash,
  bc,
  coreutils,
  e2fsprogs,
  fetchzip,
  fio,
  gawk,
  keyutils,
  killall,
  lib,
  libaio,
  libcap,
  libtool,
  libuuid,
  libxfs,
  lvm2,
  makeBinaryWrapper,
  openssl,
  perl,
  procps,
  quota,
  time,
  util-linux,
  which,
  writeShellScript,
  xfsprogs,
  gitMinimal,
  nix-update,
  acct,
  xfsdump,
  indent,
  man,
  thin-provisioning-tools,
  file,
  checkbashisms,
  findutils,
  python3Minimal,
  btrfs-progs,
  f2fs-tools,
  duperemove,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "xfstests";
  version = "2026.11.10";

  src = fetchzip {
    url = "https://git.kernel.org/pub/scm/fs/xfs/xfstests-dev.git/snapshot/xfstests-dev-v${finalAttrs.version}.tar.gz";
    hash = "sha256-gp2GUoLOqjOp4xwwiuAO7HJxuTrTGgLQZSEluinbNzE=";
  };

  nativeBuildInputs = [
    autoconf
    automake
    libtool
    pkg-config
    makeBinaryWrapper
  ];
  buildInputs = [
    acl
    attr
    gawk
    libaio
    libuuid
    libxfs
    openssl
    perl
  ];

  hardeningDisable = [ "format" ];
  enableParallelBuilding = true;

  postPatch = ''
    # Patch the destination directory
    sed -i include/builddefs.in -e "s|^PKG_LIB_DIR\s*=.*|PKG_LIB_DIR=$out/lib/xfstests|"

    # Don't canonicalize path to mkfs (in util-linux) - otherwise e.g. mkfs.ext4 isn't found
    sed -i common/config -e 's|^export MKFS_PROG=.*|export MKFS_PROG=mkfs|'

    # Move the Linux-specific test output files to the correct place, or else it will
    # try to move them at runtime. Also nuke all the irix crap.
    for f in tests/*/*.out.linux; do
      mv $f $(echo $f | sed -e 's/\.linux$//')
    done
    rm -f tests/*/*.out.irix

    # Fix up lots of impure paths
    for f in common/* tools/* tests/*/*; do
      sed -i $f -e 's|/bin/bash|${bash}/bin/bash|'
      sed -i $f -e 's|/bin/true|true|'
      sed -i $f -e 's|/usr/sbin/filefrag|${e2fsprogs}/bin/filefrag|'
      sed -i $f -e 's|hostname -s|hostname|'   # `hostname -s` seems problematic on NixOS
      sed -i $f -e 's|$(_yp_active)|1|'        # NixOS won't ever have Yellow Pages enabled
    done

    for f in src/*.c src/*.sh; do
      sed -e 's|/bin/rm|${coreutils}/bin/rm|' -i $f
      sed -e 's|/usr/bin/time|${time}/bin/time|' -i $f
    done

    sed -e 's|/usr/share/xfsprogs|${xfsprogs}/share|' -i tests/xfs/569

    patchShebangs .
  '';

  preConfigure = ''
    # The configure scripts really don't like looking in PATH at all...
    export AWK=$(type -P awk)
    export ECHO=$(type -P echo)
    export LIBTOOL=$(type -P libtool)
    export MAKE=$(type -P make)
    export SED=$(type -P sed)
    export SORT=$(type -P sort)

    make configure
  '';

  postInstall =
    let
      # Tools the test suite needs at runtime: their binaries must be reachable
      # on PATH and their manual pages on MANPATH
      runtimeDeps = [
        acct
        acl
        attr
        bc
        btrfs-progs
        checkbashisms # xfs mainteiner test
        duperemove
        e2fsprogs
        f2fs-tools
        file
        findutils
        fio
        gawk
        indent
        keyutils
        killall
        libcap
        lvm2
        man
        openssl
        perl
        procps
        python3Minimal # xfs/818 aka xfs_protofile
        quota
        thin-provisioning-tools
        util-linux
        which
        xfsdump
        xfsprogs
      ];
    in
    ''
      patchShebangs $out/lib/xfstests

      # The tests look up files relative to the working directory, so run
      # check from the installation directory
      makeBinaryWrapper $out/lib/xfstests/check $out/bin/xfstests-check \
        --chdir $out/lib/xfstests \
        --prefix PATH : ${lib.makeBinPath runtimeDeps} \
        --prefix MANPATH : ${lib.makeSearchPathOutput "man" "share/man" runtimeDeps}
    '';

  passthru = {
    tests = {
      vm-ext4 = nixosTests.xfstests;
    };
    updateScript = writeShellScript "update-xfstests" ''
      set -euo pipefail
      export PATH=${
        lib.makeBinPath [
          coreutils
          gitMinimal
          gawk
          nix-update
        ]
      }:$PATH
      VERSION="$(git ls-remote --tags --refs https://git.kernel.org/pub/scm/fs/xfs/xfstests-dev.git \
        | awk '{ print $2 }' \
        | grep '^refs/tags/v' \
        | sed 's|^refs/tags/v||' \
        | sort -V \
        | tail -n1)"
      exec nix-update --version "$VERSION" xfstests "$@"
    '';
  };

  meta = {
    description = "Torture test suite for filesystems";
    homepage = "https://git.kernel.org/pub/scm/fs/xfs/xfstests-dev.git/";
    license = lib.licenses.gpl2Only;
    maintainers = with lib.maintainers; [
      alberand
    ];
    platforms = lib.platforms.linux;
    mainProgram = "xfstests-check";
  };
})
