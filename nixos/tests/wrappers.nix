{ pkgs, lib, ... }:
let
  userUid = 1000;
  usersGid = 100;
  busybox =
    pkgs:
    pkgs.busybox.override {
      # Without this, the busybox binary drops euid to ruid for most applets, including id.
      # See https://bugs.busybox.net/show_bug.cgi?id=15101
      extraConfig = "CONFIG_FEATURE_SUID n";
    };

  secure_getenv =
    pkgs:
    pkgs.writeCBin "secure_getenv-foo" ''
      #define _GNU_SOURCE
      #include <stdio.h>
      #include <stdlib.h>
      int main(void) {
          char *x = secure_getenv("FOO");
          printf("FOO=%s", x);
          return 0;
      }
    '';
  get_at_secure =
    pkgs:
    pkgs.writeCBin "get-at_secure" ''
      #include <stdio.h>
      #include <sys/auxv.h>
      int main(void)
      {
          unsigned long secure = getauxval(AT_SECURE);
          printf("AT_SECURE=%lu\n", secure);
          return 0;
      }
    '';
in
{
  name = "wrappers";

  meta.maintainers = with lib.maintainers; [ grimmauld ];

  nodes.machine =
    { lib, pkgs, ... }:
    {
      ids.gids.users = usersGid;

      environment.systemPackages = [ pkgs.binutils ]; # needed for readelf

      users.users = {
        regular = {
          uid = userUid;
          isNormalUser = true;
        };
      };

      security.apparmor.enable = true;

      security.wrappers = {
        disabled = {
          enable = false;
          owner = "root";
          group = "root";
          setuid = true;
          source = "${busybox pkgs}/bin/busybox";
          program = "disabled_busybox";
        };
        suidRoot = {
          owner = "root";
          group = "root";
          setuid = true;
          source = "${busybox pkgs}/bin/busybox";
          program = "suid_root_busybox";
        };
        sgidRoot = {
          owner = "root";
          group = "root";
          setgid = true;
          source = "${busybox pkgs}/bin/busybox";
          program = "sgid_root_busybox";
        };
        withChown = {
          owner = "root";
          group = "root";
          source = "${pkgs.libcap}/bin/capsh";
          program = "capsh_with_chown";
          capabilities = "cap_chown+ep";
        };
        cap-secure_getenv = {
          enable = true;
          owner = "root";
          group = "root";
          capabilities = "cap_chown+ep";
          source = lib.getExe (secure_getenv pkgs);
        };
        suid-secure_getenv = {
          enable = true;
          owner = "root";
          group = "root";
          setuid = true;
          source = lib.getExe (secure_getenv pkgs);
        };
        sgid-secure_getenv = {
          enable = true;
          owner = "root";
          group = "root";
          setgid = true;
          source = lib.getExe (secure_getenv pkgs);
        };
        cap-get-at_secure = {
          enable = true;
          owner = "root";
          group = "root";
          capabilities = "cap_chown+ep";
          source = lib.getExe (get_at_secure pkgs);
        };
        suid-get-at_secure = {
          enable = true;
          owner = "root";
          group = "root";
          setuid = true;
          source = lib.getExe (get_at_secure pkgs);
        };
        sgid-get-at_secure = {
          enable = true;
          owner = "root";
          group = "root";
          setgid = true;
          source = lib.getExe (get_at_secure pkgs);
        };
      };
    };

  testScript = ''
    def cmd_as_regular(cmd):
      return "su -l regular -c '{0}'".format(cmd)

    def test_as_regular(cmd, expected):
      out = machine.succeed(cmd_as_regular(cmd)).strip()
      assert out == expected, "Expected {0} to output {1}, but got {2}".format(cmd, expected, out)

    def test_as_regular_in_userns_mapped_as_root(cmd, expected):
      out = machine.succeed(f"su -l regular -c '${pkgs.util-linux}/bin/unshare -rm {cmd}'").strip()
      assert out == expected, "Expected {0} to output {1}, but got {2}".format(cmd, expected, out)

    with subtest("busybox `id` without suid/sgid"):
      test_as_regular('${busybox pkgs}/bin/busybox id -u', '${toString userUid}')
      test_as_regular('${busybox pkgs}/bin/busybox id -ru', '${toString userUid}')
      test_as_regular('${busybox pkgs}/bin/busybox id -g', '${toString usersGid}')
      test_as_regular('${busybox pkgs}/bin/busybox id -rg', '${toString usersGid}')

    with subtest("busybox `id` suid root"):
      test_as_regular('/run/wrappers/bin/suid_root_busybox id -u', '0')
      test_as_regular('/run/wrappers/bin/suid_root_busybox id -ru', '${toString userUid}')
      test_as_regular('/run/wrappers/bin/suid_root_busybox id -g', '${toString usersGid}')
      test_as_regular('/run/wrappers/bin/suid_root_busybox id -rg', '${toString usersGid}')

    with subtest("busybox `id` sgid root"):
      test_as_regular('/run/wrappers/bin/sgid_root_busybox id -u', '${toString userUid}')
      test_as_regular('/run/wrappers/bin/sgid_root_busybox id -ru', '${toString userUid}')
      test_as_regular('/run/wrappers/bin/sgid_root_busybox id -g', '0')
      test_as_regular('/run/wrappers/bin/sgid_root_busybox id -rg', '${toString usersGid}')

    with subtest("busybox `id` in userns suid root"):
      test_as_regular_in_userns_mapped_as_root('/run/wrappers/bin/suid_root_busybox id -u', '0')
      test_as_regular_in_userns_mapped_as_root('/run/wrappers/bin/suid_root_busybox id -ru', '0')
      test_as_regular_in_userns_mapped_as_root('/run/wrappers/bin/suid_root_busybox id -g', '0')
      test_as_regular_in_userns_mapped_as_root('/run/wrappers/bin/suid_root_busybox id -rg', '0')

    with subtest("busybox `id` in userns sgid root"):
      test_as_regular_in_userns_mapped_as_root('/run/wrappers/bin/sgid_root_busybox id -u', '0')
      test_as_regular_in_userns_mapped_as_root('/run/wrappers/bin/sgid_root_busybox id -ru', '0')
      test_as_regular_in_userns_mapped_as_root('/run/wrappers/bin/sgid_root_busybox id -g', '0')
      test_as_regular_in_userns_mapped_as_root('/run/wrappers/bin/sgid_root_busybox id -rg', '0')

    with subtest("busybox `id` with suid and nonewprivs is simple reexec"):
      test_as_regular('${pkgs.util-linux}/bin/setpriv --no-new-privs /run/wrappers/bin/suid_root_busybox id -u', '${toString userUid}')
      test_as_regular('${pkgs.util-linux}/bin/setpriv --no-new-privs /run/wrappers/bin/suid_root_busybox id -ru', '${toString userUid}')
      test_as_regular('${pkgs.util-linux}/bin/setpriv --no-new-privs /run/wrappers/bin/suid_root_busybox id -g', '${toString usersGid}')
      test_as_regular('${pkgs.util-linux}/bin/setpriv --no-new-privs /run/wrappers/bin/suid_root_busybox id -rg', '${toString usersGid}')

    with subtest("busybox `id` with sgid and nonewprivs is simple reexec"):
      test_as_regular('${pkgs.util-linux}/bin/setpriv --no-new-privs /run/wrappers/bin/sgid_root_busybox id -u', '${toString userUid}')
      test_as_regular('${pkgs.util-linux}/bin/setpriv --no-new-privs /run/wrappers/bin/sgid_root_busybox id -ru', '${toString userUid}')
      test_as_regular('${pkgs.util-linux}/bin/setpriv --no-new-privs /run/wrappers/bin/sgid_root_busybox id -g', '${toString usersGid}')
      test_as_regular('${pkgs.util-linux}/bin/setpriv --no-new-privs /run/wrappers/bin/sgid_root_busybox id -rg', '${toString usersGid}')

    # We are only testing the permitted set, because it's easiest to look at with capsh.
    with subtest("capability wrappers set permitted set"):
      machine.fail(cmd_as_regular('${pkgs.libcap}/bin/capsh --has-p=CAP_CHOWN'))
      machine.fail(cmd_as_regular('${pkgs.libcap}/bin/capsh --has-p=CAP_SYS_ADMIN'))
      machine.succeed(cmd_as_regular('/run/wrappers/bin/capsh_with_chown --has-p=CAP_CHOWN'))
      machine.fail(cmd_as_regular('/run/wrappers/bin/capsh_with_chown --has-p=CAP_SYS_ADMIN'))

    # see https://github.com/NixOS/nixpkgs/pull/597236
    with subtest("wrapper is static pie"):
      elf_header = machine.succeed('readelf -h /run/wrappers/bin/suid_root_busybox')
      t.assertIn("Position-Independent Executable", elf_header)
      program_header = machine.succeed('readelf -l /run/wrappers/bin/suid_root_busybox')
      t.assertNotIn("INTERP", program_header)

    with subtest("wrapper removes some env vars"):
      # TODO: add LOCALE_ARCHIVE to this test once https://github.com/NixOS/nixpkgs/pull/604526 reaches channels
      env = machine.succeed(cmd_as_regular('LD_PRELOAD=/tmp/foo OUTPUT_CHARSET=UTF-8 HARMLESS=/tmp/bar /run/wrappers/bin/suid_root_busybox printenv'))
      t.assertNotIn("LD_PRELOAD", env)
      t.assertNotIn("OUTPUT_CHARSET", env)
      t.assertIn("HARMLESS", env)

    with subtest("AT_SECURE auxval"):
      test_as_regular('${lib.getExe (get_at_secure pkgs)}', 'AT_SECURE=0')
      test_as_regular('/run/wrappers/bin/suid-get-at_secure', 'AT_SECURE=1')
      test_as_regular('/run/wrappers/bin/sgid-get-at_secure', 'AT_SECURE=1')
      test_as_regular('/run/wrappers/bin/cap-get-at_secure', 'AT_SECURE=0') # UH OH; reexec drops AT_SECURE while also propagating capabilities, this is potentially unsafe

    with subtest("secure_getenv cleans env vars"):
      test_as_regular('FOO=bar ${lib.getExe (secure_getenv pkgs)}', 'FOO=bar')
      test_as_regular('FOO=bar /run/wrappers/bin/suid-secure_getenv', 'FOO=(null)')
      test_as_regular('FOO=bar /run/wrappers/bin/sgid-secure_getenv', 'FOO=(null)')
      test_as_regular('FOO=bar /run/wrappers/bin/cap-secure_getenv', 'FOO=bar') # UH OH; secure_getenv() does not return null on capability wrapper reexec, because secure_getenv() only checks AT_SECURE

    # Test that the only user of apparmor policy includes generated by
    # wrappers works. Ideally this'd be located in a test for the module that
    # actually makes the apparmor policy for ping, but there's no convenient
    # test for that one.
    with subtest("apparmor"):
      machine.succeed("ping -c 1 127.0.0.1")

    # Test that the disabled wrapper is not present.
    with subtest("disabled wrapper is disabled"):
      machine.fail("test -e /run/wrappers/bin/disabled_busybox")
  '';
}
