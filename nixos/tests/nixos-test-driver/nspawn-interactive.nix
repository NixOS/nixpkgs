{
  config,
  hostPkgs,
  lib,
  wayland,
  ...
}:
let
  terminal = if wayland then "foot --title=input-test" else "xterm -title input-test -e";
  vncServer = if wayland then "wayvnc" else "x11vnc";

  # This test script loads the nested driver's configuration.
  # Give that driver an empty script to avoid a circular store reference.
  interactiveConfig = hostPkgs.writers.writeJSON "interactive-driver-config.json" (
    config.interactive.driverConfiguration // { test_script = hostPkgs.emptyFile; }
  );
in
{
  _module.args.wayland = lib.mkDefault false;

  name = "nspawn-interactive" + lib.optionalString wayland "-wayland";
  meta.teams = [ lib.teams.test-driver ];

  containers.machine =
    { pkgs, ... }:
    {
      imports = [ (if wayland then ../common/wayland.nix else ../common/x11.nix) ];
      environment.systemPackages = lib.optional wayland pkgs.foot;
      virtualisation.vlans = [ ];
    };

  # Run a nested interactive driver under Xvfb, type into the container through
  # TigerVNC, and check that closing the viewer leaves the container running.
  testScript = ''
    import os
    import subprocess
    from collections.abc import Generator
    from contextlib import contextmanager

    from test_driver.driver import Driver, load_driver_configuration

    def xdotool(*args: str) -> str:
        # Match the test driver's default 15-minute wait timeout.
        return subprocess.check_output(
            ["${lib.getExe hostPkgs.xdotool}", *args], text=True, timeout=15 * 60
        ).strip()

    def wait_for_host_display() -> None:
        def can_connect(_last_try: bool) -> bool:
            return subprocess.call(
                ["${lib.getExe hostPkgs.xdotool}", "getdisplaygeometry"],
                stdout=subprocess.DEVNULL,
            ) == 0

        retry(can_connect)

    def wait_for_viewer() -> str:
        return xdotool(
            "search", "--sync", "--onlyvisible", "--name",
            r"machine \(nspawn\)",
        )

    def open_guest_terminal(machine: NspawnMachine) -> None:
        # Keep the shell prompt from replacing the terminal's window title.
        machine.execute("${terminal} bash --noprofile --norc >&2 &")
        machine.wait_for_window("input-test")

    def run_command_in_terminal(window: str, command: str) -> None:
        xdotool("windowraise", window)
        xdotool("windowfocus", "--sync", window)
        xdotool("mousemove", "--window", window, "150", "200")
        xdotool("click", "1")

        xdotool("type", "--delay", "50", command)
        xdotool("key", "Return")

    @contextmanager
    def test_display() -> Generator[None]:
        # Keep the viewer visible while debugging the outer test interactively.
        if driver.interactive and os.environ.get("DISPLAY"):
            yield
            return

        previous_display = os.environ.get("DISPLAY")
        with subprocess.Popen([
            "${lib.getExe' hostPkgs.xorg-server "Xvfb"}", ":99", "-screen", "0", "1280x1024x24", "-ac",
        ]) as display:
            os.environ["DISPLAY"] = ":99"
            try:
                yield
            finally:
                display.terminate()
                if previous_display is None:
                    os.environ.pop("DISPLAY", None)
                else:
                    os.environ["DISPLAY"] = previous_display

    with test_display():
        wait_for_host_display()

        with Driver(
            config=load_driver_configuration("${interactiveConfig}"),
            out_dir=driver.out_dir,
            logger=driver.logger,
            interactive=True,
        ) as interactive:
            machine = interactive.machines_nspawn[0]
            machine.start()

            with subtest("type through the viewer"):
                window = wait_for_viewer()
                machine.fail("ss -H -lntp | grep -w ${vncServer}")
                open_guest_terminal(machine)
                run_command_in_terminal(window, "echo viewer-input > /tmp/viewer-input")
                machine.wait_until_succeeds("grep -qx viewer-input /tmp/viewer-input")

            with subtest("driver input and screenshots use the same display"):
                machine.send_chars("discard this")
                machine.send_key("ctrl-u")
                machine.send_chars("printf '%s' 'Mixed +_-!? text' > /tmp/driver-input\n")
                machine.wait_until_succeeds(
                    "test \"$(cat /tmp/driver-input)\" = 'Mixed +_-!? text'"
                )
                machine.screenshot("guest")

            with subtest("closing the viewer leaves the container running"):
                xdotool("windowclose", window)
                machine.wait_until_fails("pgrep -x ${vncServer}")
                machine.succeed("test -s /tmp/viewer-input")
  '';
}
