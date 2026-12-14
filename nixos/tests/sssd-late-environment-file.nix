# sssd boots without its environmentFile, as with a secret that is deployed
# after the system is up. Once the file appears, sssd must start on its own,
# also after the start limit window has passed.
{ ... }:
{
  name = "sssd-late-environment-file";

  nodes.machine.services.sssd = {
    enable = true;
    environmentFile = "/run/sssd-late.env";
    config = ''
      [sssd]
      services = nss, pam
      domains = shadowutils

      [nss]

      [pam]

      [domain/shadowutils]
      id_provider = proxy
      proxy_lib_name = files
      auth_provider = proxy
      proxy_pam_target = sssd-shadowutils
      proxy_fast_alias = True
      description = $SSSD_LATE
    '';
  };

  testScript = ''
    machine.wait_for_unit("multi-user.target")
    machine.fail("systemctl is-active sssd.service")
    # Wait past the 50 s start limit window before the file appears.
    machine.sleep(70)
    print(machine.succeed("systemctl show -p ActiveState,SubState,Result sssd.service"))
    machine.succeed("echo SSSD_LATE=present > /run/sssd-late.env")
    machine.wait_for_unit("sssd.service", timeout=30)
  '';
}
