{
  name = "zoom-us-sway";

  imports = [ ./common.nix ];

  nodes.machine = {
    imports = [ ../common/user-account.nix ];

    services.getty.autologinUser = "alice";
    # Zoom checks XDG_SESSION_TYPE, which a display manager would set.
    programs.bash.loginShellInit = ''
      if [ "$(tty)" = "/dev/tty1" ]; then
        export XDG_SESSION_TYPE=wayland
        exec sway
      fi
    '';

    programs.sway.enable = true;
    environment.variables = {
      SWAYSOCK = "/tmp/sway-ipc.sock";
      # The GLES2 renderer doesn't work inside the VM.
      WLR_RENDERER = "pixman";
    };

    # Sway doesn't start with the default `-vga std`.
    virtualisation.qemu.options = [ "-vga none -device virtio-gpu-pci" ];
    virtualisation.memorySize = 2048;
  };

  testScript = ''
    import json
    import shlex

    ZOOM_CONF = "~alice/.config/zoomus.conf"


    def swaymsg(*args):
        command = shlex.join(["swaymsg", *args])
        return machine.succeed(f"su - alice -c {shlex.quote(command)}")


    def walk(node):
        yield node
        for child in node.get("nodes", []) + node.get("floating_nodes", []):
            yield from walk(child)


    def find_zoom_window():
        tree = json.loads(swaymsg("-t", "get_tree"))
        return next((n for n in walk(tree) if ZOOM_WINDOW in (n.get("name") or "")), None)


    def run_zoom(expected_shell):
        swaymsg("exec", ZOOM_COMMAND)
        wait_for_zoom_window(find_zoom_window)
        check_zoom_stays_up(find_zoom_window)
        shell = find_zoom_window()["shell"]
        stop_zoom()
        if shell != expected_shell:
            raise Exception(f"expected the {ZOOM_WINDOW} window to use {expected_shell}, not {shell}")


    check_fhsenv(
        present=[
            "usr/lib64/libpulse.so.0",
            "usr/share/xdg-desktop-portal/portals/gtk.portal",
            "usr/share/xdg-desktop-portal/portals/wlr.portal",
        ]
    )

    machine.wait_for_unit("multi-user.target")
    machine.wait_for_file("/run/user/1000/wayland-1")
    machine.wait_for_file("/tmp/sway-ipc.sock")

    with subtest("Zoom runs under XWayland by default"):
        run_zoom("xwayland")
        machine.succeed(f"grep -qx xwayland=true {ZOOM_CONF}")

    with subtest("Zoom runs natively on Wayland with xwayland=false"):
        # Zoom ignores QT_QPA_PLATFORM=wayland.
        machine.succeed(f"sed -i 's/^xwayland=true$/xwayland=false/' {ZOOM_CONF}")
        run_zoom("xdg_shell")
  '';
}
