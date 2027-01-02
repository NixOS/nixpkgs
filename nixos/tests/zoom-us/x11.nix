{
  name = "zoom-us-x11";

  imports = [ ./common.nix ];

  nodes.machine = {
    imports = [ ../common/x11.nix ];

    # Zoom must also start without libpulse.
    services.pipewire.enable = false;
  };

  testScript = ''
    def find_zoom_window():
        return next((n for n in machine.get_window_names() if ZOOM_WINDOW in n), None)

    check_fhsenv(absent=["usr/lib64/libpulse.so.0", "usr/share/xdg-desktop-portal"])

    machine.succeed("which zoom")  # fail early if this is missing
    machine.wait_for_x()
    machine.execute(ZOOM_COMMAND)

    wait_for_zoom_window(find_zoom_window)
    check_zoom_stays_up(find_zoom_window)
  '';
}
