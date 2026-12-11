{
  withDPDK ? false,

  lib,
  stdenv,

  autoconf,
  automake,
  bashInteractive,
  dpdk,
  fetchFromGitHub,
  installShellFiles,
  iproute2,
  libcap_ng,
  libpcap,
  libtool,
  makeWrapper,
  nix-update-script,
  nixosTests,
  numactl,
  openssl,
  perl,
  pkg-config,
  procps,
  python3,
  sphinxHook,
  tcpdump,
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
  testers,
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  testers,
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  unbound,
  util-linux,
  which,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = if withDPDK then "openvswitch-dpdk" else "openvswitch";
  version = "4.0.0";

  src = fetchFromGitHub {
    owner = "openvswitch";
    repo = "ovs";
    tag = "v${finalAttrs.version}";
    hash = "sha256-+WjpNJkM3AztBY1gPO6RdujGi86GDTjskJyDK16/9Dc=";
  };

  outputs = [
    "out"
    "dev"
    "lib"
    "man"
    "tools"
  ];

  strictDeps = true;

  nativeBuildInputs = [
    autoconf
    automake
    installShellFiles
    libtool
    pkg-config
    sphinxHook
    makeWrapper
  ];

  sphinxBuilders = [ "man" ];

  sphinxRoot = "./Documentation";

  buildInputs = [
    libcap_ng
    openssl
    perl
    procps
    python3
    unbound
    util-linux
    which
  ]
  ++ (lib.optionals withDPDK [
    dpdk
    numactl
    libpcap
  ]);

  preConfigure = "./boot.sh";

  configureFlags = [
    "--localstatedir=/var"
    "--sharedstatedir=/var"
    "--sbindir=$(out)/bin"
  ]
  ++ (lib.optionals withDPDK [ "--with-dpdk=shared" ]);

  # Leave /var out of this!
  installFlags = [
    "LOGDIR=$(TMPDIR)/dummy"
    "RUNDIR=$(TMPDIR)/dummy"
    "PKIDIR=$(TMPDIR)/dummy"
  ];

  enableParallelBuilding = true;

  postInstall = ''
    # Install bash completions in correct location
    rm -f $out/etc/bash_completion.d/ovs-*.bash
    installShellCompletion --cmd ovs-appctl utilities/ovs-appctl-bashcomp.bash
    installShellCompletion --cmd ovs-vsctl utilities/ovs-vsctl-bashcomp.bash

    # These commands share the ovs-appctl completion script.
    for command in ovs-dpctl ovs-ofctl ovsdb-tool; do
      ln -s ovs-appctl.bash "$out/share/bash-completion/completions/$command.bash"
    done

    mkdir -p $tools/{bin,share/openvswitch/scripts}
    mv $out/share/openvswitch/scripts/ovs-{check-dead-ifs,monitor-ipsec,vtep} $tools/share/openvswitch/scripts
    mv $out/share/openvswitch/scripts/usdt $tools/share/openvswitch/scripts
    mv $out/bin/ovs-{dpctl-top,pcap,tcpdump,tcpundump} $tools/bin

    wrapProgram $tools/bin/ovs-tcpdump \
      --prefix PATH : ${lib.makeBinPath [ tcpdump ]} \
      --prefix PYTHONPATH : $out/share/openvswitch/python
  '';

  doCheck = true;
  preCheck = ''
    export TESTSUITEFLAGS="-j$NIX_BUILD_CORES"
    export RECHECK=yes

    # Nix sandbox has no /etc/resolv.conf
    export OVS_RESOLV_CONF=/dev/null

    patchShebangs tests/
  '';

  checkPhase = ''
    runHook preCheck

    if ! make check; then
      echo "Some tests failed. Collecting logs for analysis..."
      find tests/testsuite.dir -type f -exec echo "==== Contents of {} ====" \; -exec cat {} \;
      exit 1
    fi

    runHook postCheck
  '';

  nativeCheckInputs = [
    bashInteractive # compgen is needed by the argument completion test.
    iproute2
    openssl
  ]
  ++ (with python3.pkgs; [
    netaddr
    pyparsing
    pytest
    setuptools
    tftpy
  ])
  # pyftpdlib depends on pysendfile extension, which cannot be static
  ++ lib.optionals (!stdenv.hostPlatform.isStatic) [ python3.pkgs.pyftpdlib ];

  passthru = {
    tests = {
      default = nixosTests.openvswitch;
      incus = nixosTests.incus-lts.openvswitch;
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
      pkg-config = testers.testMetaPkgConfig finalAttrs.finalPackage;
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
      pkg-config = testers.testMetaPkgConfig finalAttrs.finalPackage;
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    };

    updateScript = nix-update-script { };
  };

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
  __structuredAttrs = true;

>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  __structuredAttrs = true;

=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  meta = {
    changelog = "https://www.openvswitch.org/releases/NEWS-${finalAttrs.version}.txt";
    description = "Multilayer virtual switch";
    longDescription = ''
      Open vSwitch is a production quality, multilayer virtual switch
      licensed under the open source Apache 2.0 license. It is
      designed to enable massive network automation through
      programmatic extension, while still supporting standard
      management interfaces and protocols (e.g. NetFlow, sFlow, SPAN,
      RSPAN, CLI, LACP, 802.1ag). In addition, it is designed to
      support distribution across multiple physical servers similar
      to VMware's vNetwork distributed vswitch or Cisco's Nexus 1000V.
    '';
    homepage = "https://www.openvswitch.org/";
    license = with lib.licenses; [
      asl20
      lgpl21Plus # ovs-bugtool
      sissl11 # lib/sflow
    ];
    maintainers = with lib.maintainers; [
      adamcstephens
      booxter
      xddxdd
    ];
    platforms = lib.platforms.linux;
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    pkgConfigModules = [
      "libovsdb"
      "libopenvswitch"
      "libofproto"
      "libsflow"
    ];
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };
})
