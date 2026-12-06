{ lib, ... }:
let
  heldBootMachine = {
    testing.initrdBackdoor = true;

    # Hold the initrd and stage 2 up until test script can look at it
    boot.initrd.systemd.services.hold-initrd = {
      wantedBy = [ "initrd.target" ];
      before = [ "initrd.target" ];
      unitConfig.DefaultDependencies = false;
      serviceConfig = {
        Type = "oneshot";
        ExecStart = "script 'until [ -e /run/release-initrd ]; do sleep 0.1; done'";
      };
    };
    systemd.services = {
      hold-stage2 = {
        wantedBy = [ "multi-user.target" ];
        serviceConfig.Type = "oneshot";
        script = "until [ -e /run/release-stage2 ]; do sleep 0.1; done";
      };
      # test script needs its shell while stage 2 is held
      backdoor.before = [ "hold-stage2.service" ];
    };

    services.bootvine = {
      enable = true;
      settings = {
        console-palette.running = "light-yellow";
        timing.keep-final-frame-for = "500ms";
      };
    };
  };
in
{
  name = "bootvine";

  meta.maintainers = with lib.maintainers; [
    tfc
    wvhulle
  ];

  nodes = {
    machine = heldBootMachine;

    kmscon =
      { pkgs, ... }:
      {
        imports = [ heldBootMachine ];

        virtualisation.qemu.options = [
          "-vga none"
          "-device virtio-vga"
        ];

        services.bootvine.kmscon.enable = true;
        services.kmscon.config.font-name = "Hack Nerd Font Mono";
        fonts.packages = [ pkgs.nerd-fonts.hack ];
      };
  };

  testScript = /* python */ ''
    def foreground_terminal(node):
        return node.succeed("cat /sys/class/tty/tty0/active").strip()

    def main_process_name(node, unit):
        status, name = node.execute(
            f"cat /proc/$(systemctl show --property MainPID --value {unit})/comm"
        )
        return name.strip() if status == 0 else ""

    def kmscon_loaded_fonts(node):
        status, loaded_fonts = node.execute("journalctl -b -o cat --grep 'font_freetype: Using'")
        return loaded_fonts if status == 0 else ""

    def config_file(node):
        exec_start = node.succeed("systemctl show -p ExecStart --value bootvine.service")
        t.assertIn("--config", exec_start)
        path = exec_start.split("--config ")[1].split()[0]
        return node.succeed(f"cat {path}")

    def hand_over_in_stage2(node):
        node.succeed("touch /run/release-stage2")
        node.wait_for_unit("multi-user.target")
        t.assertIn("light-yellow", config_file(node))
        node.fail("test -e /etc/bootvine.toml")
        node.wait_until_fails("systemctl is-active bootvine.service", timeout=60)
        journal = node.succeed("journalctl -b -u bootvine -o cat")
        t.assertIn("handing the console over", journal)
        t.assertNotIn("ignoring", journal, "bootvine rejected its configuration")
        t.assertNotEqual(foreground_terminal(node), "tty12", "bootvine kept the console")
        node.wait_until_tty_matches("1", "login: ")

    machine.start()

    with subtest("bootvine draws the boot tree in the initrd"):
        machine.wait_for_unit("bootvine.service")
        t.assertIn("light-yellow", config_file(machine))
        # The initrd has no grep, so compare in Python.
        retry(lambda _: foreground_terminal(machine) == "tty12", timeout_seconds=30)
        retry(lambda _: "Initrd" in machine.succeed("cat /dev/vcs12"), timeout_seconds=30)
        machine.screenshot("1-initrd")

    machine.succeed("touch /run/release-initrd")
    machine.switch_root()

    with subtest("bootvine keeps drawing in stage 2"):
        retry(lambda _: "hold-stage2" in machine.succeed("cat /dev/vcs12"), timeout_seconds=30)
        t.assertEqual(foreground_terminal(machine), "tty12")
        machine.screenshot("2-stage2")

    with subtest("bootvine hands the console over in stage 2"):
        hand_over_in_stage2(machine)
        machine.screenshot("3-handed-over")

    with subtest("bootvine is set up for shutdown"):
        wants = machine.succeed("systemctl show -p Wants --value shutdown.target")
        t.assertIn("bootvine-shutdown.service", wants)

    machine.shutdown()
    kmscon.start()

    with subtest("kmscon draws bootvine in a Nerd Font in the initrd"):
        retry(lambda _: main_process_name(kmscon, "bootvine") == "kmscon", timeout_seconds=60)
        t.assertIn("light-yellow", config_file(kmscon))
        retry(lambda _: foreground_terminal(kmscon) == "tty12", timeout_seconds=30)
        glyphs = kmscon.succeed("journalctl -b -o verbose -u bootvine --grep 'picked glyphs'")
        t.assertIn("ICONS=Covered", glyphs, "bootvine found no Nerd Font icons in the initrd")
        retry(lambda _: kmscon_loaded_fonts(kmscon) != "", timeout_seconds=30)
        loaded_fonts = kmscon_loaded_fonts(kmscon)
        t.assertIn("[Hack Nerd Font Mono Regular]", loaded_fonts)
        t.assertIn("[Hack Nerd Font Mono Bold]", loaded_fonts)
        kmscon.screenshot("4-kmscon-initrd")

    kmscon.succeed("touch /run/release-initrd")
    kmscon.switch_root()

    with subtest("kmscon keeps drawing bootvine in stage 2"):
        retry(lambda _: main_process_name(kmscon, "bootvine") == "kmscon", timeout_seconds=30)
        t.assertEqual(foreground_terminal(kmscon), "tty12")
        kmscon.screenshot("5-kmscon-stage2")

    with subtest("bootvine in kmscon hands the console over in stage 2"):
        hand_over_in_stage2(kmscon)
  '';
}
