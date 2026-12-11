{
  lib,
  stdenv,
  bashNonInteractive,
  fetchurl,
  gitUpdater,
  cmake,
  pkg-config,
  docutils,
  libnl,
  udev,
  # This package should not depend on udevCheckHook as it's in the systemd
  # closure and would introduce another systemd build.
  python3,
  perl,
  withManPages ? !stdenv.hostPlatform.isi686,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "rdma-core";
  version = "66.0";

  # Use release tarball instead of git sources (contains pre-built man pages and avoids Pandoc dependency)
  src = fetchurl {
    url = "https://github.com/linux-rdma/rdma-core/releases/download/v${finalAttrs.version}/rdma-core-${finalAttrs.version}.tar.gz";
    hash = "sha256-oD+tuytSNQV0P/APTg+G07/W4L6s8zA1ex36j72dJGs=";
  };

  __structuredAttrs = true;
  strictDeps = true;

  outputs = [
    "out"
    "dev"
    "scripts"
  ]
  ++ lib.optionals withManPages [
    "man"
  ];

  nativeBuildInputs = [
    cmake
    pkg-config
    python3
  ]
  ++ lib.optionals withManPages [
    docutils
  ];

  buildInputs = [
    # Shebangs of the installed RDMA scripts and init scripts, among them
    # srp_daemon.sh, ibhosts, ibnodes, ibrouters, ibstatus,
    # ibswitches, dump_lfts.sh and dump_mfts.sh
    bashNonInteractive
    libnl
    perl
    python3 # Shebang of rdma_topo, moved to the scripts output
    udev
  ];

  cmakeFlags = [
    "-DCMAKE_INSTALL_RUNDIR=/run"
    "-DCMAKE_INSTALL_SHAREDSTATEDIR=/var/lib"
    "-DSYSUSERS_DIR=${placeholder "out"}/lib/sysusers.d"
    (lib.cmakeFeature "Python_EXECUTABLE" python3.pythonOnBuildForHost.interpreter)
  ]
  ++ lib.optionals (!withManPages) [
    "-DNO_MAN_PAGES=1"
  ];

  postPatch = ''
    substituteInPlace srp_daemon/srp_daemon.sh.in \
      --replace /bin/rm rm
  '';

  postInstall = ''
    # cmake script is buggy, move file manually
    mkdir -p $scripts/${perl.libPrefix}
    mv $out/share/perl5/* $scripts/${perl.libPrefix}
  '';

  postFixup = ''
    for pls in ibfindnodesusing.pl ibidsverify.pl check_lft_balance.pl; do
      echo "wrapping $pls"
      substituteInPlace $out/bin/$pls \
        --replace-fail "${perl}/bin/perl" "${perl}/bin/perl -I $scripts/${perl.libPrefix}"
      moveToOutput bin/$pls "$scripts"
    done
    # Keep python3 out of the closure of out
    moveToOutput bin/rdma_topo "$scripts"
  '';

  doInstallCheck = true;

  passthru.updateScript = gitUpdater {
    url = "https://github.com/linux-rdma/rdma-core.git";
    rev-prefix = "v";
  };

  outputChecks.out.disallowedRequisites = [
    perl
  ];

  meta = {
    description = "RDMA Core Userspace Libraries and Daemons";
    homepage = "https://github.com/linux-rdma/rdma-core";
    license = lib.licenses.gpl2Only;
    platforms = lib.platforms.linux;
    badPlatforms = [ lib.systems.inspect.platformPatterns.isStatic ];
    maintainers = [ lib.maintainers.markuskowa ];
  };
})
