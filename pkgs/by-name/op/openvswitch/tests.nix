{ openvswitch, testers }:

let
  systemTestData = openvswitch.overrideAttrs {
    doCheck = false;
    outputs = [ "out" ];
    installPhase = "cp -a . $out";
    postInstall = "";
    dontFixup = true;
  };
in
testers.runNixOSTest {
  name = "openvswitch-system-tests-kernel";

  nodes.machine =
    { pkgs, ... }:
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
      boot.kernelModules = [ "tun" ];

      networking = {
        firewall.enable = false;
        useDHCP = false;
      };

      # Configure records the interpreter's absolute path in the testsuite.
      environment.variables.PYTHONPATH = "${python}/${pkgs.python3.sitePackages}";

      environment.systemPackages = with pkgs; [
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
      ];
    };

  testScript = ''
    machine.wait_for_unit("multi-user.target")
    machine.succeed(
        "mkdir -p /build",
        # Makefiles contain absolute references to the build directory.
        "cp -a ${systemTestData} /build/source",
        "chmod -R u+w /build/source",
        r"""
        if ! make -C /build/source check-kernel >&2; then
          cat /build/source/tests/system-kmod-testsuite.log >&2
          exit 1
        fi
        """,
    )
  '';
}
