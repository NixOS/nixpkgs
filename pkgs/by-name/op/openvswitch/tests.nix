{
  lib,
  openvswitch,
  dpdk,
  testers,
  withDPDK ? false,
}:

let
  hugepageCount = 1024;
  hugepageSizeMiB = 2;

  mode = if withDPDK then "dpdk" else "kernel";
  suites = {
    kernel = {
      makeTarget = "check-kernel";
      testSuite = "system-kmod-testsuite";
    };
    dpdk = {
      makeTarget = "check-dpdk";
      testSuite = "system-dpdk-testsuite";
    };
  };
  suite = suites.${mode};

  systemTestData = openvswitch.overrideAttrs {
    doCheck = false;
    outputs = [ "out" ];
    installPhase = "cp -a . $out";
    postInstall = "";
    dontFixup = true;
  };
in
testers.runNixOSTest {
  name = "openvswitch-system-tests-${mode}";

  nodes.machine =
    { options, pkgs, ... }:
    let
      python = pkgs.python3.withPackages (
        ps: with ps; [
          packaging
          pyftpdlib
          tftpy
        ]
      );
    in
    {
      virtualisation = lib.optionalAttrs withDPDK {
        cores = 8; # Some tests assume 8+ CPUs.
        memorySize = options.virtualisation.memorySize.default + hugepageCount * hugepageSizeMiB;
      };

      # Reserve hugepages for OVS and testpmd.
      boot.kernelParams = lib.optionals withDPDK [
        "hugepagesz=${toString hugepageSizeMiB}M"
        "hugepages=${toString hugepageCount}"
      ];
      boot.kernelModules = [ "tun" ];

      networking = {
        firewall.enable = false;
        useDHCP = false;
      };

      # Configure records the interpreter's absolute path in the testsuite.
      environment.variables.PYTHONPATH = "${python}/${pkgs.python3.sitePackages}";

      environment.systemPackages =
        with pkgs;
        [
          conntrack-tools
          curl
          ethtool
          gnumake
          iproute2
          iptables
          iputils
          kmod
          lftp
          net-tools
          netcat-openbsd
          procps
          tcpdump
          util-linux
          which
          python
          # Upstream tests still invoke the ping6 compatibility command.
          # https://mail.openvswitch.org/pipermail/ovs-dev/2026-December/439449.html
          (writeShellScriptBin "ping6" ''
            exec ${iputils}/bin/ping -6 "$@"
          '')
        ]
        ++ lib.optional withDPDK dpdk;
    };

  testScript = ''
    machine.wait_for_unit("multi-user.target")
  ''
  + lib.optionalString withDPDK ''
    machine.wait_for_unit("dev-hugepages.mount")
  ''
  + ''
    machine.succeed(
        "mkdir -p /build",
        # Makefiles contain absolute references to the build directory.
        "cp -a ${systemTestData} /build/source",
        "chmod -R u+w /build/source",
        r"""
        if ! make -C /build/source ${suite.makeTarget} >&2; then
          cat /build/source/tests/${suite.testSuite}.log >&2
          exit 1
        fi
        """,
    )
  '';
}
