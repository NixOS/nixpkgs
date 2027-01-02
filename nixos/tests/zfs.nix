{
  system,
  pkgs,
  runTest,
}:

let
  inherit (pkgs) lib;

  serialDevice =
    (import ../lib/qemu-common.nix {
      inherit lib;
      inherit (pkgs) stdenv;
    }).qemuSerialDevice;

  makeZfsTest =
    {
      kernelPackages,
      zfsPackage,
      extraTest ? "",
    }:
    runTest {
      name = zfsPackage.kernelModuleAttribute;
      meta.maintainers = with lib.maintainers; [ elvishjerricco ];

      nodes.machine =
        {
          pkgs,
          lib,
          ...
        }:
        let
          usersharePath = "/var/lib/samba/usershares";
        in
        {
          virtualisation = {
            emptyDiskImages = [
              4096
              4096
            ];
            useBootLoader = true;
            useEFIBoot = true;
          };
          boot.loader.systemd-boot.enable = true;
          boot.loader.timeout = 0;
          boot.loader.efi.canTouchEfiVariables = true;
          networking.hostId = "deadbeef";
          boot.kernelPackages = kernelPackages;
          boot.zfs.package = zfsPackage;
          boot.supportedFilesystems = [ "zfs" ];

          environment.systemPackages = [ pkgs.parted ];

          # /dev/disk/by-id doesn't get populated in the NixOS test framework
          boot.zfs.devNodes = "/dev/disk/by-uuid";

          boot.zfs.forceImportRoot = lib.mkDefault false;

          specialisation.samba.configuration = {
            services.samba = {
              enable = true;
              settings.global = {
                "registry shares" = true;
                "usershare path" = "${usersharePath}";
                "usershare allow guests" = true;
                "usershare max shares" = "100";
                "usershare owner only" = false;
              };
            };
            systemd.services.samba-smbd.serviceConfig.ExecStartPre =
              "${pkgs.coreutils}/bin/mkdir -m +t -p ${usersharePath}";
            virtualisation.fileSystems = {
              "/tmp/mnt" = {
                device = "rpool/root";
                fsType = "zfs";
              };
            };
          };

          specialisation.encryption.configuration = {
            boot.zfs.requestEncryptionCredentials = [ "automatic" ];
            virtualisation.fileSystems."/automatic" = {
              device = "automatic";
              fsType = "zfs";
            };
            virtualisation.fileSystems."/manual" = {
              device = "manual";
              fsType = "zfs";
            };
            virtualisation.fileSystems."/manual/encrypted" = {
              device = "manual/encrypted";
              fsType = "zfs";
              options = [ "noauto" ];
            };
            virtualisation.fileSystems."/manual/httpkey" = {
              device = "manual/httpkey";
              fsType = "zfs";
              options = [ "noauto" ];
            };
          };

          specialisation.forcepool.configuration = {
            systemd.services.zfs-import-forcepool.wantedBy = lib.mkVMOverride [ "forcepool.mount" ];
            systemd.targets.zfs.wantedBy = lib.mkVMOverride [ ];
            boot.zfs.forceImportAll = true;
            boot.zfs.forceImportRoot = true;
            virtualisation.fileSystems."/forcepool" = {
              device = "forcepool";
              fsType = "zfs";
              options = [ "noauto" ];
            };
          };

          services.nginx = {
            enable = true;
            virtualHosts = {
              localhost = {
                locations = {
                  "/zfskey" = {
                    return = ''200 "httpkeyabc"'';
                  };
                };
              };
            };
          };
        };

      testScript =
        { nodes, ... }:
        let
          samba = nodes.machine.specialisation.samba.configuration.system.build.toplevel;
          encryption = nodes.machine.specialisation.encryption.configuration.system.build.toplevel;
          forcepool = nodes.machine.specialisation.forcepool.configuration.system.build.toplevel;
        in
        # python
        ''
          machine.wait_for_unit("multi-user.target")
          machine.succeed(
              "zpool status",
              "parted --script /dev/vdb mklabel msdos",
              "parted --script /dev/vdb -- mkpart primary 1024M -1s",
              "parted --script /dev/vdc mklabel msdos",
              "parted --script /dev/vdc -- mkpart primary 1024M -1s",
          )

          with subtest("sharesmb works"):
              machine.succeed(
                  "zpool create rpool /dev/vdb1",
                  "zfs create -o mountpoint=legacy rpool/root",
                  # shared datasets cannot have legacy mountpoint
                  "zfs create rpool/shared_smb",
                  "${samba}/bin/switch-to-configuration boot",
                  "sync",
              )
              machine.crash()
              machine.wait_for_unit("multi-user.target")
              machine.succeed("zfs set sharesmb=on rpool/shared_smb")
              machine.succeed(
                  "smbclient -gNL localhost | grep rpool_shared_smb",
                  "umount /tmp/mnt",
                  "zpool destroy rpool",
              )

          with subtest("encryption works"):
              machine.succeed(
                  'echo password | zpool create -O mountpoint=legacy '
                  + "-O encryption=aes-256-gcm -O keyformat=passphrase automatic /dev/vdb1",
                  "zpool create -O mountpoint=legacy manual /dev/vdc1",
                  "echo otherpass | zfs create "
                  + "-o encryption=aes-256-gcm -o keyformat=passphrase manual/encrypted",
                  "zfs create -o encryption=aes-256-gcm -o keyformat=passphrase "
                  + "-o keylocation=http://localhost/zfskey manual/httpkey",
                  "${encryption}/bin/switch-to-configuration boot",
                  "sync",
                  "zpool export automatic",
                  "zpool export manual",
              )
              machine.crash()
              machine.start()
              machine.wait_for_console_text("Starting password query on")
              machine.send_console("password\n")
              machine.wait_for_unit("multi-user.target")
              machine.succeed(
                  "zfs get -Ho value keystatus manual/encrypted | grep -Fx unavailable",
                  "echo otherpass | zfs load-key manual/encrypted",
                  "systemctl start manual-encrypted.mount",
                  "zfs load-key manual/httpkey",
                  "systemctl start manual-httpkey.mount",
                  "umount /automatic /manual/encrypted /manual/httpkey /manual",
                  "zpool destroy automatic",
                  "zpool destroy manual",
              )

          with subtest("boot.zfs.forceImportAll works"):
              machine.succeed(
                  "rm /etc/hostid",
                  "zgenhostid deadcafe",
                  "zpool create forcepool /dev/vdb1 -O mountpoint=legacy",
                  "${forcepool}/bin/switch-to-configuration boot",
                  "rm /etc/hostid",
                  "sync",
              )
              machine.crash()
              machine.wait_for_unit("multi-user.target")
              machine.fail("zpool import forcepool")
              machine.succeed(
                  "systemctl start forcepool.mount",
                  "mount | grep forcepool",
              )
        ''
        + extraTest;

    };

in
{
  series_2_3 = makeZfsTest {
    zfsPackage = pkgs.zfs_2_3;
    kernelPackages = pkgs.linuxPackages;
  };

  series_2_4 = makeZfsTest {
    zfsPackage = pkgs.zfs_2_4;
    kernelPackages = pkgs.linuxPackages;
  };

  unstable = makeZfsTest {
    zfsPackage = pkgs.zfs_unstable;
    kernelPackages = pkgs.linuxPackages;
  };

  installerBoot =
    (import ./installer.nix {
      inherit system;
    }).separateBootZfs;

  installer =
    (import ./installer.nix {
      inherit system;
    }).zfsroot;

  expand-partitions = runTest {
    name = "multi-disk-zfs";
    nodes = {
      machine =
        { pkgs, ... }:
        {
          environment.systemPackages = [ pkgs.parted ];
          boot.supportedFilesystems = [ "zfs" ];
          networking.hostId = "00000000";

          virtualisation = {
            emptyDiskImages = [
              20480
              20480
              20480
              20480
              20480
              20480
            ];
          };

          specialisation.resize.configuration = {
            services.zfs.expandOnBoot = [ "tank" ];
          };
        };
    };

    testScript =
      { nodes, ... }:
      ''
        start_all()
        machine.wait_for_unit("default.target")
        print(machine.succeed('mount'))

        print(machine.succeed('parted --script /dev/vdb -- mklabel gpt'))
        print(machine.succeed('parted --script /dev/vdb -- mkpart primary 1M 70M'))

        print(machine.succeed('parted --script /dev/vdc -- mklabel gpt'))
        print(machine.succeed('parted --script /dev/vdc -- mkpart primary 1M 70M'))

        print(machine.succeed('zpool create tank mirror /dev/vdb1 /dev/vdc1 mirror /dev/vdd /dev/vde mirror /dev/vdf /dev/vdg'))
        print(machine.succeed('zpool list -v'))
        print(machine.succeed('mount'))
        start_size = int(machine.succeed('df -k --output=size /tank | tail -n1').strip())

        print(machine.succeed("/run/current-system/specialisation/resize/bin/switch-to-configuration test >&2"))
        machine.wait_for_unit("zpool-expand-pools.service")
        machine.wait_for_unit("zpool-expand@tank.service")

        print(machine.succeed('zpool list -v'))
        new_size = int(machine.succeed('df -k --output=size /tank | tail -n1').strip())

        if (new_size - start_size) > 20000000:
          print("Disk grew appropriately.")
        else:
          print(f"Disk went from {start_size} to {new_size}, which doesn't seem right.")
          exit(1)
      '';
  };

  zfs-mount-generator = runTest {
    name = "zfs-mount-generator";
    nodes.machine =
      { ... }:
      {
        boot.supportedFilesystems = [ "zfs" ];
        networking.hostId = "00000000";
        virtualisation = {
          emptyDiskImages = [ 4096 ];
        };
      };

    testScript = ''
      from datetime import timedelta

      machine.wait_for_unit("multi-user.target")

      machine.succeed(
          "zpool create -O mountpoint=none test /dev/vdb",

          # Enable list caching for the test pool.
          "mkdir /etc/zfs/zfs-list.cache",
          "touch /etc/zfs/zfs-list.cache/test",

          # Trigger the zedlet.
          "zfs create -o mountpoint=/tmp/foo test/foo",
      )

      # Wait for the zedlet to update the cache with the new dataset.
      machine.wait_until_succeeds(
          "grep -F test/foo /etc/zfs/zfs-list.cache/test",
          timeout=timedelta(seconds=120)
      )

      machine.succeed(
          # Rerun systemd generators.
          "systemctl daemon-reload",
          "systemctl cat tmp-foo.mount | grep zfs-mount-generator",
          "systemctl is-active tmp-foo.mount",
      )
    '';
  };

  initrd-extra-pool = runTest {
    name = "zfs-initrd-extra-pool";

    nodes = {
      server =
        { config, pkgs, ... }:
        let
          eth1Addrs = config.networking.interfaces.eth1.ipv4.addresses;
        in
        {
          virtualisation = {
            emptyDiskImages = [ 4096 ];
            useBootLoader = true;
            useEFIBoot = true;
          };
          boot.loader.systemd-boot.enable = true;
          boot.loader.timeout = 0;
          boot.loader.efi.canTouchEfiVariables = true;
          networking.hostId = "deadbeef";
          boot.supportedFilesystems = [ "zfs" ];
          boot.zfs.devNodes = "/dev/disk/by-uuid";
          boot.zfs.forceImportRoot = false;
          environment.systemPackages = [ pkgs.parted ];
          environment.etc."initrd_ssh_host_ed25519_key" = {
            source = ./initrd-network-ssh/ssh_host_ed25519_key;
            mode = "0600";
          };

          specialisation.initrdExtraPool.configuration = {
            boot.zfs.pools.extra.importInInitrd = true;
            boot.zfs.pools.broken.importInInitrd = true;
            virtualisation.fileSystems."/mnt/extra-legacy" = {
              device = "extra/legacy";
              fsType = "zfs";
            };
            boot.initrd.network = {
              enable = true;
              flushBeforeStage2 = true;
              ssh = {
                enable = true;
                port = 22;
                authorizedKeys = [
                  ''command="systemctl default" ${lib.readFile ./initrd-network-ssh/id_ed25519.pub}''
                ];
                hostKeys = [ "/etc/initrd_ssh_host_ed25519_key" ];
              };
            };
            boot.initrd.systemd.network.networks."10-test-eth1" = {
              matchConfig.Name = "eth1";
              address = map (a: "${a.address}/${toString a.prefixLength}") eth1Addrs;
            };
          };
        };

      client =
        { nodes, ... }:
        {
          environment.etc = {
            knownHosts.text = "server,${nodes.server.networking.primaryIPAddress} ${lib.readFile ./initrd-network-ssh/ssh_host_ed25519_key.pub}";
            sshKey = {
              source = ./initrd-network-ssh/id_ed25519;
              mode = "0600";
            };
          };
        };
    };

    testScript =
      { nodes, ... }:
      let
        initrdExtraPool = nodes.server.specialisation.initrdExtraPool.configuration.system.build.toplevel;
        unlockScript = pkgs.writeText "unlock-initrd-ssh.py" ''
          import os, pty, select, subprocess, time

          master, slave = pty.openpty()
          p = subprocess.Popen(
              [
                  "ssh",
                  "-tt",
                  "-i", "/etc/sshKey",
                  "-o", "UserKnownHostsFile=/etc/knownHosts",
                  "root@server",
              ],
              stdin=slave,
              stdout=slave,
              stderr=slave,
              close_fds=True,
          )
          os.close(slave)
          buf = b""
          sent = False
          deadline = time.time() + 300
          while time.time() < deadline:
              r, _, _ = select.select([master], [], [], 0.5)
              if r:
                  try:
                      chunk = os.read(master, 4096)
                  except OSError:
                      break
                  if not chunk:
                      break
                  buf += chunk
                  if not sent and b"Enter key for extra:" in buf:
                      os.write(master, b"extrapass\n")
                      sent = True
                      deadline = min(deadline, time.time() + 10)
              elif p.poll() is not None:
                  break
          if p.poll() is None:
              p.terminate()
              try:
                  p.wait(timeout=5)
              except subprocess.TimeoutExpired:
                  p.kill()
                  p.wait()
          os.close(master)
          assert sent, f"never saw prompt: {buf!r}"
        '';
      in
      # python
      ''
        client.start()
        server.start()
        server.wait_for_unit("multi-user.target")
        client.wait_for_unit("network.target")

        server.succeed(
            "parted --script /dev/vdb mklabel msdos",
            "parted --script /dev/vdb -- mkpart primary 1024M 2048M",
            "parted --script /dev/vdb -- mkpart primary 2048M -1s",
            "echo extrapass | zpool create -O encryption=aes-256-gcm -O keyformat=passphrase extra /dev/vdb1",
            "echo ok > /extra/hello",
            "zfs create -o mountpoint=legacy extra/legacy",
            "mkdir -p /mnt/extra-legacy",
            "mount -t zfs extra/legacy /mnt/extra-legacy",
            "echo legacy > /mnt/extra-legacy/hello",
            "umount /mnt/extra-legacy",
            "echo brokenpass > /tmp/broken.key",
            "zpool create -O mountpoint=none -O encryption=aes-256-gcm -O keyformat=passphrase -O keylocation=file:///tmp/broken.key broken /dev/vdb2",
            "rm /tmp/broken.key",
            "${initrdExtraPool}/bin/switch-to-configuration boot",
            "sync",
            "zpool export extra",
            "zpool export broken",
        )

        server.crash()
        server.start()

        # Confirm the failing sibling pool finishes failing before unlocking extra,
        # proving wantedBy = [ "zfs-import.target" ] keeps stage-1 unlock alive.
        server.wait_for_console_text('Failed to start Import ZFS pool "broken"')
        client.wait_for_open_port(22, "server")

        # Unlock the non-root pool over initrd SSH via command="systemctl default".
        client.succeed("${pkgs.python3}/bin/python3 ${unlockScript}")

        server.wait_for_unit("multi-user.target")
        server.succeed(
            "zfs get -Ho value keystatus extra | grep -Fx available",
            "zfs get -Ho value keystatus broken | grep -Fx unavailable",
            "grep -Fx ok /extra/hello",
            "grep -Fx legacy /mnt/extra-legacy/hello",
        )
        server.fail("systemctl cat zfs-import-extra.service")
        server.fail("systemctl cat zfs-import-broken.service")
        server.fail("journalctl -b | grep -i 'ordering cycle'")
      '';
  };

  keyring-credentials = runTest {
    name = "zfs-keyring-credentials";

    nodes.machine =
      { config, pkgs, ... }:
      {
        virtualisation = {
          emptyDiskImages = [
            4096
            4096
          ];
          useBootLoader = true;
          useEFIBoot = true;
        };
        boot.loader.systemd-boot.enable = true;
        boot.loader.timeout = 0;
        boot.loader.efi.canTouchEfiVariables = true;
        networking.hostId = "deadbeef";
        # Only enable ZFS directly on the parent node (for pool setup) so that
        # stage1ToStage2 and stage1PerDataset exercise importInInitrd auto-enabling it.
        boot.supportedFilesystems.zfs = lib.mkIf (!config.isSpecialisation) true;
        boot.zfs.devNodes = "/dev/disk/by-uuid";
        boot.zfs.forceImportRoot = false;
        environment.systemPackages = [
          pkgs.parted
          pkgs.keyutils
        ];

        specialisation.stage1Shared.configuration = {
          boot.zfs.keyringKeyName = "zfs";
          boot.zfs.pools.pool1.importInInitrd = true;
          boot.zfs.pools.pool2.importInInitrd = true;
          virtualisation.fileSystems."/mnt/pool1-noauto" = {
            device = "pool1/noauto";
            fsType = "zfs";
            options = [ "noauto" ];
          };
        };

        specialisation.stage1ToStage2.configuration = {
          boot.zfs.keyringKeyName = "zfs";
          boot.zfs.pools.pool1.importInInitrd = true;
          boot.zfs.extraPools = [ "pool2" ];
        };

        specialisation.stage1PerDataset.configuration = {
          boot.zfs.useKeyringForCredentials = true;
          boot.zfs.clearKeyringAfterInitrd = true;
          boot.zfs.pools.pool1.importInInitrd = true;
          boot.zfs.pools.pool2.importInInitrd = true;
        };

        specialisation.stage1ClearShared.configuration = {
          boot.zfs.keyringKeyName = "zfs";
          boot.zfs.clearKeyringAfterInitrd = true;
          boot.zfs.pools.pool1.importInInitrd = true;
          boot.zfs.pools.pool2.importInInitrd = true;
        };
      };

    testScript =
      { nodes, ... }:
      let
        stage1Shared = nodes.machine.specialisation.stage1Shared.configuration.system.build.toplevel;
        stage1ToStage2 = nodes.machine.specialisation.stage1ToStage2.configuration.system.build.toplevel;
        stage1PerDataset =
          nodes.machine.specialisation.stage1PerDataset.configuration.system.build.toplevel;
        stage1ClearShared =
          nodes.machine.specialisation.stage1ClearShared.configuration.system.build.toplevel;
      in
      # python
      ''
        machine.wait_for_unit("multi-user.target")
        machine.succeed(
            "parted --script /dev/vdb mklabel msdos",
            "parted --script /dev/vdb -- mkpart primary 1024M -1s",
            "parted --script /dev/vdc mklabel msdos",
            "parted --script /dev/vdc -- mkpart primary 1024M -1s",
        )

        with subtest("two stage-1 pools share cached passphrase with retry and fallback"):
            machine.succeed(
                "echo sharedpass | zpool create -O encryption=aes-256-gcm -O keyformat=passphrase pool1 /dev/vdb1",
                "zfs create -o mountpoint=legacy pool1/noauto",
                "echo sharedpass | zpool create -O encryption=aes-256-gcm -O keyformat=passphrase pool2 /dev/vdc1",
                "echo otherpass | zfs create -o encryption=aes-256-gcm -o keyformat=passphrase pool2/other",
                "${stage1Shared}/bin/switch-to-configuration boot",
                "sync",
                "zpool export pool1",
                "zpool export pool2",
            )
            machine.crash()
            machine.start()
            # Submit an empty line, then mistype once, then enter the shared passphrase.
            # The second pool must unlock without another prompt via --accept-cached --multiple.
            # Wait only on the prompt line to avoid reordering races with journald stderr.
            machine.wait_for_console_text("Starting password query on /dev/${serialDevice}.")
            machine.send_console("\n")
            machine.wait_for_console_text("Starting password query on /dev/${serialDevice}.")
            machine.send_console("wrongpass\n")
            machine.wait_for_console_text("Starting password query on /dev/${serialDevice}.")
            machine.send_console("sharedpass\n")
            # pool2/other uses a different passphrase, so it must fall back to a prompt.
            machine.wait_for_console_text("Starting password query on /dev/${serialDevice}.")
            machine.send_console("otherpass\n")
            machine.wait_for_unit("multi-user.target")
            console_log = machine.get_console_log()
            assert console_log.count("Starting password query on /dev/${serialDevice}.") == 4
            assert "Enter key for pool2/other:" in console_log
            # Empty Enter, wrongpass, and the pool2/other fallback must each print
            # "Incorrect key" once; earlier failed cached keys must stay quiet.
            assert console_log.count("Incorrect key") == 3
            assert console_log.count("Incorrect key provided for 'pool2/other'") == 1
            machine.succeed(
                "zfs get -Ho value keystatus pool1 | grep -Fx available",
                "zfs get -Ho value keystatus pool2 | grep -Fx available",
                "zfs get -Ho value keystatus pool2/other | grep -Fx available",
                "mountpoint -q /pool1",
                "mountpoint -q /pool2",
                "mountpoint -q /pool2/other",
                "test \"$(stat -c %a /run/zfs-load-key.lock)\" = 600",
            )
            machine.fail("mountpoint -q /mnt/pool1-noauto")
            machine.succeed(
                "mkdir -p /mnt/pool1-noauto",
                "mount /mnt/pool1-noauto",
                "mountpoint -q /mnt/pool1-noauto",
                "systemd-run --wait -p KeyringMode=shared keyctl search @u user zfs",
            )
            machine.fail("journalctl -b | grep -i 'ordering cycle'")

        with subtest("stage-1 cached passphrase unlocks stage-2 extraPool"):
            machine.succeed(
                "zfs destroy pool2/other",
                "${stage1ToStage2}/bin/switch-to-configuration boot",
                "sync",
                "zpool export pool1",
                "zpool export pool2",
            )
            machine.crash()
            machine.start()
            # Enter the passphrase only once in stage 1; pool2 unlocks in stage 2.
            machine.wait_for_console_text("Starting password query on /dev/${serialDevice}.")
            machine.send_console("sharedpass\n")
            machine.wait_for_unit("multi-user.target")
            assert machine.get_console_log().count("Starting password query on /dev/${serialDevice}.") == 1
            machine.succeed(
                "systemctl is-active zfs-import-pool2.service",
                "zfs get -Ho value keystatus pool1 | grep -Fx available",
                "zfs get -Ho value keystatus pool2 | grep -Fx available",
                "mountpoint -q /pool1",
                "mountpoint -q /pool2",
            )
            machine.fail("journalctl -b | grep -i 'ordering cycle'")

        with subtest("per-dataset keyring mode prompts separately per dataset"):
            machine.succeed(
                "echo sharedpass | zfs create -o encryption=aes-256-gcm -o keyformat=passphrase pool2/same",
                "${stage1PerDataset}/bin/switch-to-configuration boot",
                "sync",
                "zpool export pool1",
                "zpool export pool2",
            )
            machine.crash()
            machine.start()
            for _ in range(3):
                machine.wait_for_console_text("Starting password query on /dev/${serialDevice}.")
                machine.send_console("sharedpass\n")
            machine.wait_for_unit("multi-user.target")
            assert machine.get_console_log().count("Starting password query on /dev/${serialDevice}.") == 3
            machine.fail("systemd-run --wait -p KeyringMode=shared keyctl search @u user zfs-pool1")
            machine.fail("systemd-run --wait -p KeyringMode=shared keyctl search @u user zfs-pool2")
            machine.fail("systemd-run --wait -p KeyringMode=shared keyctl search @u user zfs-pool2/same")
            machine.succeed(
                "zfs get -Ho value keystatus pool1 | grep -Fx available",
                "zfs get -Ho value keystatus pool2 | grep -Fx available",
                "zfs get -Ho value keystatus pool2/same | grep -Fx available",
                "mountpoint -q /pool1",
                "mountpoint -q /pool2",
                "mountpoint -q /pool2/same",
            )
            machine.fail("journalctl -b | grep -i 'ordering cycle'")

        with subtest("clearKeyringAfterInitrd revokes shared cached passphrase before stage 2"):
            machine.succeed(
                "zfs destroy pool2/same",
                "${stage1ClearShared}/bin/switch-to-configuration boot",
                "sync",
                "zpool export pool1",
                "zpool export pool2",
            )
            machine.crash()
            machine.start()
            # Enter the passphrase once; both stage-1 pools unlock before clearing @u.
            machine.wait_for_console_text("Starting password query on /dev/${serialDevice}.")
            machine.send_console("sharedpass\n")
            machine.wait_for_unit("multi-user.target")
            assert machine.get_console_log().count("Starting password query on /dev/${serialDevice}.") == 1
            machine.fail("systemd-run --wait -p KeyringMode=shared keyctl search @u user zfs")
            machine.succeed(
                "zfs get -Ho value keystatus pool1 | grep -Fx available",
                "zfs get -Ho value keystatus pool2 | grep -Fx available",
                "mountpoint -q /pool1",
                "mountpoint -q /pool2",
                "zfs create pool2/after-clear",
                "mountpoint -q /pool2/after-clear",
            )
            machine.fail("journalctl -b | grep -i 'ordering cycle'")
      '';
  };
}
