{ lib, ... }:
{

  name = "activation-etc-overlay-mutable";

  meta.maintainers = with lib.maintainers; [ nikstur ];

  nodes.machine =
    { pkgs, ... }:
    {
      system.etc.overlay.enable = true;
      system.etc.overlay.mutable = true;

      environment.etc = {
        lowerfilemount = {
          text = "";
          mode = "0644";
        };
        modetest = {
          text = "foo";
          mode = "300";
        };
        modetest2 = {
          text = "foo";
          mode = "0300";
        };
        # Small regular file: inlined into the metadata erofs image.
        inlinetest = {
          text = "inline-content\n";
          mode = "0640";
        };
        # Empty regular file: served directly from the metadata erofs image
        # without payload or content.
        emptytest = {
          text = "";
          mode = "0644";
        };
        # Large regular file (>4096 bytes): served from the basedir data layer
        # via overlay redirect, not inlined.
        bigfile = {
          text = lib.strings.replicate 5000 "a";
          mode = "0644";
        };
      };

      # The state on its own filesystem must be mounted before the initrd uses it.
      virtualisation.emptyDiskImages = [ 256 ];
      virtualisation.fileSystems."/.rw-etc" = {
        device = "/dev/vdb";
        fsType = "ext4";
        autoFormat = true;
        neededForBoot = true;
      };
      # Without this delay the mount can win the race by chance.
      boot.initrd.systemd.services.delay-rw-etc = {
        wantedBy = [ "sysroot-.rw\\x2detc.mount" ];
        before = [ "sysroot-.rw\\x2detc.mount" ];
        after = [ "sysroot-nix-store.mount" ];
        unitConfig.DefaultDependencies = false;
        serviceConfig = {
          Type = "oneshot";
          ExecStart = "/bin/sleep 3";
        };
      };

      specialisation.new-generation.configuration = {
        environment.etc."newgen".text = "newgen";
        # Regression test for https://github.com/NixOS/nixpkgs/issues/505475:
        # A symlink in a subdirectory that does not exist in the base generation's
        # lowerdir. If something creates that subdirectory at runtime before
        # switching (e.g. stage-2-init.sh creating /etc/nixos), overlayfs makes it
        # opaque, hiding lowerdir content added by the new generation.
        environment.etc."nixos/newlink".source = pkgs.emptyDirectory;
      };
      specialisation.newer-generation.configuration = {
        environment.etc."newergen".text = "newergen";
      };
    };

  testScript =
    { nodes, ... }:
    # python
    ''
      newergen = machine.succeed("realpath /run/current-system/specialisation/newer-generation/bin/switch-to-configuration").rstrip()

      with subtest("/etc is mounted as an overlay"):
        machine.succeed("findmnt --kernel --type overlay /etc")
        machine.succeed("findmnt --noheadings /.rw-etc")

      with subtest("modes work correctly"):
        machine.succeed("stat --format '%F' /etc/modetest | tee /dev/stderr | grep -Eq '^regular file$'")
        machine.succeed("stat --format '%a' /etc/modetest | tee /dev/stderr | grep -Eq '^300$'")
        machine.succeed("stat --format '%F' /etc/modetest2 | tee /dev/stderr | grep -Eq '^regular file$'")
        machine.succeed("stat --format '%a' /etc/modetest2 | tee /dev/stderr | grep -Eq '^300$'")

      with subtest("/etc/nixos created by stage-2-init is opaque in upperdir"):
        # stage-2-init.sh unconditionally runs `install -d /etc/nixos`. Since
        # /nixos is not in the lowerdir, overlayfs creates it as an opaque dir
        # in the upperdir. Verify this precondition for the regression test below.
        machine.succeed("test -d /.rw-etc/upper/nixos")
        print(machine.succeed("getfattr -h -d -m 'trusted.overlay' /.rw-etc/upper/nixos 2>&1 || true"))

      # The metadata layer is passed to overlayfs by fd, so it is not
      # visible in the filesystem. Loop-mount the image to inspect it.
      machine.succeed("mkdir -p /tmp/etc-metadata && mount -t erofs -o ro,loop ${nodes.machine.system.build.etcMetadataImage} /tmp/etc-metadata")

      with subtest("small regular files are inlined into the metadata image"):
        assert machine.succeed("cat /etc/inlinetest") == "inline-content\n"
        machine.succeed("stat --format '%a' /etc/inlinetest | tee /dev/stderr | grep -Eq '^640$'")
        # Inlined files are stored in the metadata erofs image, not redirected
        # to the basedir data layer, so they carry no overlay redirect xattr.
        machine.fail("getfattr -h -n trusted.overlay.redirect /tmp/etc-metadata/inlinetest")

      with subtest("empty regular files are served from the metadata image"):
        assert machine.succeed("cat /etc/emptytest") == ""
        machine.succeed("stat --format '%F %s %a' /etc/emptytest | tee /dev/stderr | grep -Eq '^regular empty file 0 644$'")
        machine.fail("getfattr -h -n trusted.overlay.redirect /tmp/etc-metadata/emptytest")

      with subtest("large regular files are served from the basedir"):
        assert machine.succeed("wc -c < /etc/bigfile").strip() == "5000"
        assert machine.succeed("head -c 10 /etc/bigfile") == "aaaaaaaaaa"
        machine.succeed("getfattr -h -n trusted.overlay.redirect /tmp/etc-metadata/bigfile")

      machine.succeed("umount /tmp/etc-metadata")

      with subtest("switching to the same generation does not remount"):
        out = machine.succeed("/run/current-system/bin/switch-to-configuration test 2>&1")
        assert "/etc is already up to date" in out, out

      with subtest("a switch restores /etc/static"):
        machine.succeed("ln -sfn /nonexistent /etc/static")
        machine.succeed("/run/current-system/bin/switch-to-configuration test")
        assert machine.succeed("readlink /etc/static") == "${nodes.machine.system.build.etc}/etc\n"

      with subtest("the initrd didn't get rebuilt"):
        machine.succeed("test /run/current-system/initrd -ef /run/current-system/specialisation/new-generation/initrd")

      with subtest("switching to a new generation"):
        machine.fail("stat /etc/newgen")
        machine.succeed("echo -n 'mutable' > /etc/mutable")

        # Users can mount things on paths that are not UTF-8.
        machine.succeed(r"mkdir $'/tmp/\xff' && mount -t tmpfs tmpfs $'/tmp/\xff'")

        # Directory submount, target only in upperdir.
        machine.succeed("mkdir /etc/mountpoint")
        machine.succeed("mount -t tmpfs tmpfs /etc/mountpoint")
        machine.succeed("touch /etc/mountpoint/extra-file")

        # File submount, target only in upperdir.
        machine.succeed("touch /etc/filemount")
        machine.succeed("mount --bind /dev/null /etc/filemount")

        # File submount, target only in lowerdir.
        machine.succeed("mount --bind /dev/null /etc/lowerfilemount")

        # RestrictSUIDSGID= makes openat2 fail with ENOSYS.
        machine.succeed(
            "systemd-run --wait --collect --pipe -p RestrictSUIDSGID=yes -- "
            "/run/current-system/specialisation/new-generation/bin/switch-to-configuration switch"
        )

        assert machine.succeed("cat /etc/newgen") == "newgen"
        assert machine.succeed("cat /etc/mutable") == "mutable"

        # Regression test for https://github.com/NixOS/nixpkgs/issues/505475:
        # The opaque /etc/nixos in the upperdir (created by stage-2-init.sh
        # before /nixos existed in the lowerdir) must not hide lowerdir entries
        # added by the new generation. The activation script must have cleared
        # the stale opaque marker.
        print(machine.succeed("ls -la /etc/nixos/"))
        machine.succeed("test -L /etc/nixos/newlink")
        machine.fail("getfattr -h -n trusted.overlay.opaque /.rw-etc/upper/nixos")

        print(machine.succeed("findmnt /etc/mountpoint"))
        print(machine.succeed("stat /etc/mountpoint/extra-file"))
        print(machine.succeed("findmnt /etc/filemount"))
        print(machine.succeed("findmnt /etc/lowerfilemount"))
        machine.fail("test -e /.rw-etc/upper/lowerfilemount")

        machine.succeed(f"{newergen} switch")
        assert machine.succeed("cat /etc/newergen") == "newergen"

      with subtest("stale opaque markers are cleared by initrd on boot (NixOS/nixpkgs#505475)"):
        # Simulate the bug precondition: an opaque /pam.d in the upperdir.
        # /pam.d is guaranteed to exist as a directory in the metadata layer.
        machine.succeed("mkdir -p /.rw-etc/upper/pam.d")
        machine.succeed("setfattr -h -n trusted.overlay.opaque -v y /.rw-etc/upper/pam.d")
        machine.succeed("getfattr -h -n trusted.overlay.opaque /.rw-etc/upper/pam.d")
        # Also create a non-opaque upperdir directory that exists in the
        # metadata layer, to ensure the cleanup tolerates the already-clear
        # case.
        machine.succeed("mkdir -p /.rw-etc/upper/systemd")

        # Reboot and verify the initrd cleared the opaque marker.
        machine.shutdown()
        machine.start()
        machine.wait_for_unit("multi-user.target")
        machine.fail("getfattr -h -n trusted.overlay.opaque /.rw-etc/upper/pam.d")
        machine.succeed("test -e /etc/pam.d/login")
    '';
}
