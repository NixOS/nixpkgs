{ ... }:
{
  name = "wezterm";
  meta.maintainers = [ ];

  nodes.machine = {
    programs.wezterm = {
      enable = true;
      settings = {
        font_size = 10;
        color_scheme = "FunForrest";
        wayland_window_background_blur = false;
        enable_scroll_bar = true;
        window_background_image = "/home/ulysses/Pictures/yogul.jpg";
        window_background_image_hsb = {
          brightness = 0.1;
          hue = 1.0;
          saturation = 1.0;
        };
      };
      extraConfig = ''
        wezterm.on("gui-startup", function(cmd)
          local tab, pane, window = wezterm.mux.spawn_window(cmd or {})
          window:gui_window():perform_action(wezterm.action.ToggleFullScreen, pane)
        end)
      '';
    };
  };

  testScript = ''
    start_all()
    machine.wait_for_unit("multi-user.target")

    config = machine.succeed("cat /etc/xdg/wezterm/wezterm.lua")
    print(config)

    assert 'local wezterm = require("wezterm")' in config
    assert "local config = wezterm.config_builder()" in config
    assert 'config["font_size"] = 10' in config
    assert 'config["color_scheme"] = "FunForrest"' in config
    assert 'config["wayland_window_background_blur"] = false' in config
    assert 'config["enable_scroll_bar"] = true' in config
    assert 'config["window_background_image"] = "/home/ulysses/Pictures/yogul.jpg"' in config
    assert 'config["window_background_image_hsb"] =' in config
    assert '["brightness"] = 0.1' in config
    assert '["hue"] = 1' in config
    assert '["saturation"] = 1' in config
    assert 'wezterm.on("gui-startup", function(cmd)' in config
    assert "window:gui_window():perform_action(wezterm.action.ToggleFullScreen, pane)" in config
    assert config.rstrip().endswith("return config")

    # Verify wezterm is installed.
    machine.succeed("command -v wezterm")
    machine.succeed("wezterm --version")
  '';
}
