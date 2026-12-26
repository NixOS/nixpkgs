{ pkgs, ... }:
{
  name = "initrdSecrets";
  meta = {
    inherit (pkgs.limine.meta) maintainers;
  };

  nodes.machine =
    { ... }:
    {
      virtualisation.useBootLoader = true;
      virtualisation.useEFIBoot = true;

      boot.loader.limine.enable = true;
      boot.loader.limine.efiSupport = true;
      boot.loader.timeout = 0;

      # Outside the store, so that the test can change it.
      boot.initrd.secrets."/secret" = "/var/lib/secret";
    };

  testScript = ''
    import re

    machine.start()
    machine.wait_for_unit("multi-user.target")

    for content in ["old", "new"]:
        with subtest(f"Installs the initrd secrets containing {content}"):
            machine.succeed(f"echo {content} > /var/lib/secret")
            machine.succeed("/run/current-system/bin/switch-to-configuration boot")
            conf = machine.succeed("cat /boot/limine/limine.conf")
            references = set(re.findall(r"boot\(\):(/limine/kernels/\S+-secrets)#(\w+)", conf))
            assert len(references) == 1, conf
            [(path, checksum)] = references
            assert machine.succeed(f"b2sum /boot{path}").split()[0] == checksum
            installed = machine.succeed("ls /boot/limine/kernels | grep -c secrets")
            assert installed.strip() == "1", installed
  '';
}
