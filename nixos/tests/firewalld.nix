{ lib, pkgs, ... }:
{
  name = "firewalld";
  meta.maintainers = with pkgs.lib.maintainers; [
    prince213
  ];

  nodes = {
    walled = {
      networking.nftables.enable = true;
      services.firewalld.enable = true;
      services.httpd.enable = true;
      services.httpd.adminAddr = "foo@example.org";
    };

    open = {
      networking.nftables.enable = true;
      networking.firewall.checkReversePath = "strict";
      services.firewalld = {
        enable = true;
        settings.DefaultZone = "trusted";
      };
      services.httpd.enable = true;
      services.httpd.adminAddr = "foo@example.org";
    };
  };

  testScript = ''
    start_all()

    walled.wait_for_unit("firewalld")
    walled.wait_for_unit("httpd")
    # https://github.com/firewalld/firewalld/issues/1571
    walled.wait_until_succeeds("firewall-cmd --state")
    walled.succeed("firewall-cmd --query-service=dhcpv6-client")

    open.wait_for_unit("network.target")

    with subtest("reverse path filtering"):
      walled.succeed("test $(sysctl -n net.ipv4.conf.all.rp_filter) = 2")
      walled.succeed("grep -Fx IPv6_rpfilter=loose /etc/firewalld/firewalld.conf")
      open.succeed("test $(sysctl -n net.ipv4.conf.all.rp_filter) = 1")
      open.succeed("grep -Fx IPv6_rpfilter=strict /etc/firewalld/firewalld.conf")

    with subtest("walled local httpd works"):
      walled.succeed("curl -v http://localhost/ >&2")

    with subtest("incoming connections are blocked"):
      open.fail("curl --fail --connect-timeout 2 http://walled/ >&2")

    with subtest("outgoing connections are allowed"):
      walled.succeed("curl -v http://open/ >&2")

    with subtest("runtime configuration can be changed"):
      walled.succeed("firewall-cmd --add-service=http")
      open.succeed("curl -v http://walled/ >&2")

    with subtest("runtime configuration are not permanent"):
      walled.succeed("firewall-cmd --complete-reload")
      open.fail("curl --fail --connect-timeout 2 http://walled/ >&2")
  '';
}
