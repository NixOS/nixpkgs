{
  runTestOn,
  lib,
}:

let
  testSystems = [
    "x86_64-linux"
    "aarch64-linux"
  ];

  commonTest = pkgs: {
    node.pkgsReadOnly = false;
    nodeDefaults.nixpkgs = {
      buildPlatform = pkgs.stdenv.buildPlatform.system;
      hostPlatform = "aarch64-linux";
    };
    requiredFeatures.kvm = false;
  };

  dtbs =
    pkgs: compatible: marker:
    pkgs.runCommand "dtbs-auto-${marker}"
      {
        nativeBuildInputs = [
          pkgs.buildPackages.dtc
          pkgs.qemu
        ];
      }
      ''
        mkdir -p $out/vendor
        qemu-system-aarch64 \
          -machine virt,gic-version=max,accel=tcg,acpi=off,dumpdtb=$out/vendor/board.dtb \
          -cpu max \
          -display none -serial none
        fdtput -t s $out/vendor/board.dtb / compatible "${compatible}"
        fdtput -t s $out/vendor/board.dtb / nixos-test "${marker}"
      '';

  hwids =
    pkgs: compatible: hardwareId: filename:
    pkgs.writeTextDir filename (
      builtins.toJSON {
        type = "devicetree";
        name = "QEMU automatic DTB selection test";
        inherit compatible;
        hwids = [ hardwareId ];
      }
    );

  autopenPrivateKey =
    pkgs:
    pkgs.runCommand "autopen-test-private-key.pem" { nativeBuildInputs = [ pkgs.openssl ]; } ''
      dd if=${pkgs.autopen.testSigningKey} bs=1 skip=72 count=1769 status=none \
        | openssl rsa -inform DER -outform PEM -out $out
    '';

  automatic =
    {
      package,
      database ? null,
      priority ? 50,
      dtbs ? [ "${package}/vendor/board.dtb" ],
    }:
    {
      enable = true;
      name = lib.mkOverride priority null;
      package = lib.mkOverride priority package;
      autoSelect = {
        enable = true;
        dtbs = lib.mkOverride priority dtbs;
        hwidDatabase = lib.mkOverride priority database;
      };
    };

in
{
  systemdBoot = runTestOn testSystems (
    { pkgs, ... }:
    let
      compatible = "linux,dummy-virt";
      packageA = pkgs.runCommand "dtbs-auto-discovered" { } ''
        mkdir -p $out/vendor
        cp ${unmatchedPackage}/vendor/board.dtb $out/vendor/00-unmatched.dtb
        cp ${dtbs pkgs compatible "a"}/vendor/board.dtb $out/vendor/99-matching.dtb
      '';
      packageB = dtbs pkgs compatible "b";
      fixedPackage = dtbs pkgs compatible "fixed";
      unmatchedPackage = dtbs pkgs "vendor,unmatched" "unmatched";
      database = pkgs.symlinkJoin {
        name = "device-tree-auto-test-hwids";
        paths = [
          (hwids pkgs compatible "01234567-89ab-5def-8123-456789abcdef" "matching.json")
          (hwids pkgs "vendor,unmatched" "12345678-89ab-5def-8123-456789abcdef" "unmatched.json")
        ];
      };
    in
    {
      name = "device-tree-auto-systemd-boot";
      imports = [ (commonTest pkgs) ];
      meta.teams = [ lib.teams.boot-security ];

      nodes.machine =
        {
          config,
          lib,
          pkgs,
          ...
        }:
        let
          diskImage = import ../lib/make-disk-image.nix {
            inherit config lib pkgs;
            label = "nixos";
            format = "qcow2";
            partitionTableType = "efi";
            touchEFIVars = true;
            installBootLoader = true;
            bootSize = "512M";
            copyChannel = false;
          };
        in
        {
          virtualisation = {
            useBootLoader = lib.mkForce false;
            directBoot.enable = false;
            useEFIBoot = true;
            efi.variables = "${diskImage}/efi-vars.fd";
            qemu.options = [
              "-machine"
              "virt,acpi=off"
            ];
          };
          system.build.diskImage = diskImage;
          boot.loader = {
            systemd-boot.enable = true;
            efi.canTouchEfiVariables = true;
            timeout = 0;
          };
          environment.systemPackages = [ pkgs.dtc ];
          environment.etc."machine-id".text = "1234567890abcdef1234567890abcdef\n";
          nix.enable = true;
          system.switch.enable = true;

          hardware.deviceTree = automatic {
            package = packageA;
            inherit database;
            dtbs = null;
          };
          specialisation.other.configuration.hardware.deviceTree = automatic {
            package = packageB;
            inherit database;
            priority = 0;
          };
          specialisation.fixed.configuration.hardware.deviceTree =
            automatic {
              package = fixedPackage;
              priority = 0;
            }
            // {
              name = lib.mkOverride 0 "vendor/board.dtb";
            };
          specialisation.unmatched.configuration.hardware.deviceTree = automatic {
            package = unmatchedPackage;
            priority = 0;
          };
        };

      testScript =
        { nodes, ... }:
        let
          kernelFile = nodes.machine.system.boot.loader.kernelFile;
          autoKernel = nodes.machine.system.build.deviceTreeAutoKernel;
        in
        ''
          import json
          import os
          import subprocess
          import tempfile

          def inspect_uki(path):
              output = subprocess.check_output([
                  "${pkgs.buildPackages.systemdUkify}/lib/systemd/ukify",
                  "--json=short",
                  "inspect",
                  path,
              ], text=True)
              return json.loads(output)

          def check_marker(expected):
              marker = machine.succeed("fdtget /sys/firmware/fdt / nixos-test").strip()
              assert marker == expected, f"expected {expected}, got {marker}"

          def select_specialisation(name):
              entries = machine.succeed(
                  f"grep --files-with-matches --fixed-strings 'title NixOS ({name})' /boot/loader/entries/nixos-*.conf"
              ).strip().splitlines()
              assert len(entries) == 1, entries
              entry = os.path.basename(entries[0])
              machine.succeed(f"sed -i 's/^default .*/default {entry}/' /boot/loader/loader.conf")

          sections = inspect_uki("${autoKernel}/${kernelFile}")
          assert ".linux" in sections, sections.keys()
          assert ".dtbauto" in sections, sections.keys()
          assert ".hwids" in sections, sections.keys()
          assert ".cmdline" not in sections, sections.keys()
          assert ".initrd" not in sections, sections.keys()

          with open("${nodes.machine.system.build.deviceTreeAuto.selectedDTBPaths}") as f:
              discovered_dtbs = f.read().splitlines()
          assert discovered_dtbs == [
              "${packageA}/vendor/00-unmatched.dtb",
              "${packageA}/vendor/99-matching.dtb",
          ], discovered_dtbs

          with open("${nodes.machine.system.build.toplevel}/boot.json") as f:
              bootspec = json.load(f)
          assert bootspec["org.nixos.systemd-boot"]["efiKernel"] == "${autoKernel}/${kernelFile}"

          with open("${nodes.machine.specialisation.fixed.configuration.system.build.toplevel}/boot.json") as f:
              fixed_bootspec = json.load(f)
          fixed_extension = fixed_bootspec["org.nixos.systemd-boot"]
          assert "efiKernel" not in fixed_extension
          assert fixed_extension["devicetree"] == "${fixedPackage}/vendor/board.dtb"

          tmp_disk_image = tempfile.NamedTemporaryFile()
          subprocess.run([
              "${lib.getExe' nodes.machine.virtualisation.qemu.package "qemu-img"}",
              "create",
              "-f",
              "qcow2",
              "-b",
              "${nodes.machine.system.build.diskImage}/nixos.qcow2",
              "-F",
              "qcow2",
              tmp_disk_image.name,
          ], check=True)
          os.environ["NIX_DISK_IMAGE"] = tmp_disk_image.name

          machine.start()
          machine.wait_for_unit("multi-user.target")
          check_marker("a")

          select_specialisation("other")
          machine.shutdown()
          machine.start()
          machine.wait_for_unit("multi-user.target")
          check_marker("b")

          select_specialisation("fixed")
          machine.shutdown()
          machine.start()
          machine.wait_for_unit("multi-user.target")
          check_marker("fixed")

          select_specialisation("unmatched")
          machine.shutdown()
          machine.start()
          machine.wait_for_unit("multi-user.target")
          machine.fail("fdtget /sys/firmware/fdt / nixos-test")
        '';
    }
  );

  # QEMU TCG resets when a DTB is installed in an ACPI-mode guest.
  hwid = runTestOn [ "aarch64-linux" ] (
    { pkgs, ... }:
    let
      package = dtbs pkgs "vendor,hwid-only" "hwid";
      # CHID for manufacturer "NixOS" and product "DTBAutoTest".
      database = hwids pkgs "vendor,hwid-only" "4706856a-1d4b-546c-b2bb-3b363b6fa06b" "qemu.json";
    in
    {
      name = "device-tree-auto-hwid";
      meta.teams = [ lib.teams.boot-security ];

      nodes.machine =
        { pkgs, ... }:
        {
          virtualisation = {
            useBootLoader = true;
            useEFIBoot = true;
            qemu.options = [
              "-machine"
              "virt,acpi=on"
              "-smbios"
              "type=1,manufacturer=NixOS,product=DTBAutoTest"
            ];
          };
          boot.loader = {
            systemd-boot.enable = true;
            efi.canTouchEfiVariables = true;
            timeout = 0;
          };
          environment.systemPackages = [ pkgs.dtc ];
          environment.etc."machine-id".text = "1234567890abcdef1234567890abcdef\n";
          nix.enable = true;
          system.switch.enable = true;

          hardware.deviceTree = automatic {
            inherit package database;
          };
        };

      testScript = ''
        machine.start()
        machine.wait_for_unit("multi-user.target")
        chids = machine.succeed("systemd-analyze chid")
        assert "4706856a-1d4b-546c-b2bb-3b363b6fa06b" in chids.lower(), chids
        marker = machine.succeed("fdtget /sys/firmware/fdt / nixos-test").strip()
        assert marker == "hwid", marker
      '';
    }
  );

  fullUkiSecureBoot = runTestOn testSystems (
    { pkgs, ... }:
    let
      compatible = "linux,dummy-virt";
      package = dtbs pkgs compatible "uki";
      changedPackage = dtbs pkgs compatible "changed";
      database = hwids pkgs compatible "01234567-89ab-5def-8123-456789abcdef" "qemu.json";
      rootPartitionLabel = "root";
    in
    {
      name = "device-tree-auto-full-uki-secure-boot";
      imports = [ (commonTest pkgs) ];
      meta.teams = [ lib.teams.boot-security ];

      nodes.machine =
        {
          config,
          lib,
          pkgs,
          ...
        }:
        let
          certificate = pkgs.autopen.x509.mkSelfSignedCertificate {
            name = "insecure-test-uefi-certificate-long-lived";
            signingKey = pkgs.autopen.testSigningKey;
            certificateParams = {
              purpose = "code-signing";
              commonName = "INSECURE TEST CERTIFICATE, DO NOT TRUST";
              notBefore = "1970-01-01T00:00:00Z";
              lifetimeDays = 365;
            };
            meta.description = "Insecure long-lived test UEFI Secure Boot certificate";
          };
          signedUki = pkgs.autopen.authenticode.mkSignedPe {
            pname = "nixos-auto-signed";
            version = "1";
            signingKey = pkgs.autopen.testSigningKey;
            inherit certificate;
            peFile = "${config.system.build.uki}/${config.system.boot.loader.ukiFile}";
            meta.description = "Automatic-DTB NixOS UKI signed with the autopen test key";
          };
          checkedUki =
            pkgs.runCommand "checked-auto-signed-uki"
              {
                nativeBuildInputs = [ pkgs.authenticodeCheckHook ];
                authenticodeCertificate = certificate;
              }
              ''
                mkdir -p $out
                cp ${signedUki} $out/${config.system.boot.loader.ukiFile}
              '';
        in
        {
          imports = [ ../modules/image/repart.nix ];

          virtualisation = {
            directBoot.enable = false;
            mountHostNixStore = false;
            useEFIBoot = true;
            qemu.options = [
              "-machine"
              "virt,acpi=off"
            ];
          };
          boot.loader.grub.enable = false;

          system.image.id = "nixos-auto-dtb";
          system.image.version = "1";
          virtualisation.fileSystems = lib.mkForce {
            "/" = {
              device = "/dev/disk/by-partlabel/${rootPartitionLabel}";
              fsType = "ext4";
            };
          };

          hardware.deviceTree = automatic {
            inherit package database;
          };
          environment.systemPackages = with pkgs; [
            dtc
            openssl
            sbctl
          ];

          image.repart = {
            enable = true;
            name = "device-tree-auto-uki";
            sectorSize = 512;
            partitions = {
              esp = {
                contents = {
                  "/EFI/BOOT/BOOT${lib.toUpper config.nixpkgs.hostPlatform.efiArch}.EFI".source =
                    "${checkedUki}/${config.system.boot.loader.ukiFile}";
                };
                repartConfig = {
                  Type = "esp";
                  Format = "vfat";
                  SizeMinBytes = "128M";
                };
              };
              root = {
                storePaths = [
                  config.system.build.toplevel
                  certificate
                  (autopenPrivateKey pkgs)
                ];
                repartConfig = {
                  Type = "root";
                  Format = "ext4";
                  Label = rootPartitionLabel;
                  Minimize = "guess";
                };
              };
            };
          };
        };

      testScript =
        { nodes, ... }:
        let
          certificate = pkgs.autopen.x509.mkSelfSignedCertificate {
            name = "insecure-test-uefi-certificate-long-lived";
            signingKey = pkgs.autopen.testSigningKey;
            certificateParams = {
              purpose = "code-signing";
              commonName = "INSECURE TEST CERTIFICATE, DO NOT TRUST";
              notBefore = "1970-01-01T00:00:00Z";
              lifetimeDays = 365;
            };
            meta.description = "Insecure long-lived test UEFI Secure Boot certificate";
          };
          privateKey = autopenPrivateKey pkgs;
          changedConfig = pkgs.runCommand "ukify-auto-changed.conf" { } ''
            cp ${nodes.machine.boot.uki.configFile} $out
            chmod +w $out
            substituteInPlace $out --replace-fail \
              ${package}/vendor/board.dtb ${changedPackage}/vendor/board.dtb
          '';
          kernelFile = nodes.machine.system.boot.loader.kernelFile;
          autoKernel = nodes.machine.system.build.deviceTreeAutoKernel;
          uki = nodes.machine.system.build.uki;
          ukiFile = nodes.machine.system.boot.loader.ukiFile;
        in
        ''
          import json
          import os
          import subprocess
          import tempfile

          def inspect_uki(path):
              output = subprocess.check_output([
                  "${pkgs.buildPackages.systemdUkify}/lib/systemd/ukify",
                  "--json=short",
                  "inspect",
                  path,
              ], text=True)
              return json.loads(output)

          def check_marker(expected):
              marker = machine.succeed("fdtget /sys/firmware/fdt / nixos-test").strip()
              assert marker == expected, f"expected {expected}, got {marker}"

          def calculate_measurements(config):
              output = subprocess.check_output([
                  "${pkgs.buildPackages.systemdUkify}/lib/systemd/ukify",
                  "build",
                  "--config=" + config,
                  "--measure",
                  "--pcr-banks=sha256",
                  "--json=short",
                  "--output=/dev/null",
              ], text=True)
              return json.loads(output)

          expected_measurements = calculate_measurements("${nodes.machine.boot.uki.configFile}")
          changed_measurements = calculate_measurements("${changedConfig}")
          assert expected_measurements["sha256"][0]["phase"] == "enter-initrd"
          assert expected_measurements["sha256"][0]["pcr"] == 11
          assert expected_measurements["sha256"][0]["hash"] != changed_measurements["sha256"][0]["hash"]

          compatibility_sections = inspect_uki("${autoKernel}/${kernelFile}")
          assert ".cmdline" not in compatibility_sections, compatibility_sections.keys()
          assert ".initrd" not in compatibility_sections, compatibility_sections.keys()

          full_sections = inspect_uki("${uki}/${ukiFile}")
          assert ".linux" in full_sections, full_sections.keys()
          assert ".dtbauto" in full_sections, full_sections.keys()
          assert ".hwids" in full_sections, full_sections.keys()
          assert ".cmdline" in full_sections, full_sections.keys()
          assert ".initrd" in full_sections, full_sections.keys()

          tmp_disk_image = tempfile.NamedTemporaryFile()
          subprocess.run([
              "${lib.getExe' nodes.machine.virtualisation.qemu.package "qemu-img"}",
              "create",
              "-f",
              "qcow2",
              "-b",
              "${nodes.machine.system.build.image}/${nodes.machine.image.filePath}",
              "-F",
              "raw",
              tmp_disk_image.name,
          ], check=True)
          os.environ["NIX_DISK_IMAGE"] = tmp_disk_image.name

          machine.start(allow_reboot=True)
          machine.wait_for_unit("multi-user.target")
          check_marker("uki")

          machine.succeed("sbctl create-keys")
          machine.succeed(
              "openssl x509 -inform DER -in ${certificate} -outform PEM -out /tmp/autopen.pem"
          )
          for hierarchy in ["PK", "KEK", "db"]:
              machine.succeed(f"install -Dm600 ${privateKey} /var/lib/sbctl/keys/{hierarchy}/{hierarchy}.key")
              machine.succeed(f"install -Dm644 /tmp/autopen.pem /var/lib/sbctl/keys/{hierarchy}/{hierarchy}.pem")
          machine.succeed("sbctl enroll-keys --yes-this-might-brick-my-machine")

          machine.reboot()
          machine.wait_for_unit("multi-user.target")
          check_marker("uki")
          bootctl_status = machine.succeed("bootctl status")
          assert "Secure Boot: enabled" in bootctl_status, bootctl_status
        '';
    }
  );

  installerIso = runTestOn testSystems (
    { pkgs, ... }:
    let
      compatible = "linux,dummy-virt";
      package = dtbs pkgs compatible "iso";
      specialPackage = dtbs pkgs compatible "special";
      database = hwids pkgs compatible "01234567-89ab-5def-8123-456789abcdef" "qemu.json";
      guestPkgs =
        if pkgs.stdenv.hostPlatform.isAarch64 then pkgs else pkgs.pkgsCross.aarch64-multiplatform;
      mkIso =
        specialOnly:
        import ../lib/eval-config.nix {
          system = null;
          modules = [
            ../modules/installer/cd-dvd/installation-cd-minimal.nix
            ../modules/testing/test-instrumentation.nix
            {
              nixpkgs = {
                buildPlatform = pkgs.stdenv.buildPlatform.system;
                hostPlatform = "aarch64-linux";
              };
              isoImage.showConfiguration = lib.mkDefault (!specialOnly);
              hardware.deviceTree = automatic {
                inherit package database;
              };
              specialisation.other.configuration = {
                isoImage.showConfiguration = specialOnly;
                hardware.deviceTree = automatic {
                  package = specialPackage;
                  inherit database;
                  priority = 0;
                };
              };
            }
            (
              { pkgs, ... }:
              {
                environment.systemPackages = [ pkgs.dtc ];
              }
            )
          ];
        };
      iso = mkIso false;
      specialIso = mkIso true;
      startCommand =
        image:
        let
          ovmf = guestPkgs.OVMF;
        in
        lib.concatStringsSep " " [
          "${lib.getExe' pkgs.qemu_test "qemu-system-aarch64"}"
          "-machine virt,gic-version=max,accel=tcg,acpi=off"
          "-cpu max"
          "-m 2048"
          "-netdev user,id=net0"
          "-device virtio-net-pci,netdev=net0"
          "-cdrom ${image.config.system.build.isoImage}/iso/${image.config.system.build.isoImage.isoName}"
          "-drive if=pflash,format=raw,unit=0,readonly=on,file=${ovmf.firmware}"
          "-drive if=pflash,format=raw,unit=1,readonly=on,file=${ovmf.variables}"
        ];
    in
    {
      name = "device-tree-auto-installer-iso";
      imports = [ (commonTest pkgs) ];
      meta.teams = [ lib.teams.boot-security ];
      nodes = { };
      testScript = ''
        special_kernel = "/boot/${specialIso.config.specialisation.other.configuration.system.build.deviceTreeAutoKernel}/${specialIso.config.specialisation.other.configuration.system.boot.loader.kernelFile}"

        base_machine = create_machine("${startCommand iso}", name="base")
        base_machine.start()
        base_machine.wait_for_unit("multi-user.target")
        marker = base_machine.succeed("fdtget /sys/firmware/fdt / nixos-test").strip()
        assert marker == "iso", marker
        base_machine.shutdown()

        special_machine = create_machine("${startCommand specialIso}", name="special")
        special_machine.start()
        special_machine.wait_for_unit("multi-user.target")
        marker = special_machine.succeed("fdtget /sys/firmware/fdt / nixos-test").strip()
        assert marker == "special", marker
        grub_config = special_machine.succeed("cat /iso/EFI/BOOT/grub.cfg")
        assert special_kernel in grub_config, grub_config
        special_machine.succeed(f"test -f /iso{special_kernel}")
        special_machine.shutdown()
      '';
    }
  );

  verityUki = runTestOn testSystems (
    { pkgs, ... }:
    let
      compatible = "linux,dummy-virt";
      package = dtbs pkgs compatible "verity";
      database = hwids pkgs compatible "01234567-89ab-5def-8123-456789abcdef" "qemu.json";
    in
    {
      name = "device-tree-auto-verity-uki";
      imports = [ (commonTest pkgs) ];
      meta.teams = [ lib.teams.boot-security ];

      nodes.machine =
        {
          config,
          lib,
          pkgs,
          ...
        }:
        {
          imports = [ ../modules/image/repart.nix ];

          virtualisation = {
            directBoot.enable = false;
            mountHostNixStore = false;
            useEFIBoot = true;
            qemu.options = [
              "-machine"
              "virt,acpi=off"
            ];
            fileSystems = lib.mkVMOverride { };
          };
          fileSystems."/" = {
            fsType = "tmpfs";
            options = [ "mode=0755" ];
          };
          boot.loader.grub.enable = false;

          hardware.deviceTree = automatic {
            inherit package database;
          };
          environment.systemPackages = [ pkgs.dtc ];

          image.repart = {
            enable = true;
            verityStore = {
              enable = true;
              ukiPath = "/EFI/BOOT/BOOT${lib.toUpper config.nixpkgs.hostPlatform.efiArch}.EFI";
            };
            name = "device-tree-auto-verity";
            partitions.${config.image.repart.verityStore.partitionIds.esp}.repartConfig = {
              Type = "esp";
              Format = "vfat";
              SizeMinBytes = "128M";
            };
          };
        };

      testScript =
        { nodes, ... }:
        ''
          import os
          import subprocess
          import tempfile

          tmp_disk_image = tempfile.NamedTemporaryFile()
          subprocess.run([
              "${lib.getExe' nodes.machine.virtualisation.qemu.package "qemu-img"}",
              "create",
              "-f",
              "qcow2",
              "-b",
              "${nodes.machine.system.build.image}/${nodes.machine.image.filePath}",
              "-F",
              "raw",
              tmp_disk_image.name,
          ], check=True)
          os.environ["NIX_DISK_IMAGE"] = tmp_disk_image.name

          machine.start()
          machine.wait_for_unit("multi-user.target")
          marker = machine.succeed("fdtget /sys/firmware/fdt / nixos-test").strip()
          assert marker == "verity", marker
          verity_info = machine.succeed("dmsetup info --target verity usr")
          assert "ACTIVE" in verity_info, verity_info
        '';
    }
  );
}
