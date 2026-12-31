{ lib, ... }:
{
  name = "wezterm";
  meta.maintainers = [ ];

  nodes.machine =
    { pkgs, ... }:
    {
      programs.wezterm = {
        enable = true;
        enableMuxServer = true;
        fullScreen = true;
        scrollBar.enable = true;
        plugins = [ pkgs.weztermPlugins.chord ];
        settings = {
          font_size = 10;
          color_scheme = "FunForrest";
          wayland_window_background_blur = false;
          window_background_image = "/home/ulysses/Pictures/yogul.jpg";
          window_background_image_hsb = {
            brightness = 0.1;
            hue = 1.0;
            saturation = 1.0;
          };
        };
      };
    };

  testScript =
    { nodes, ... }:
    let
      cfg = nodes.machine.programs.wezterm;
      chord = builtins.head cfg.plugins;
      weztermWithPlugins = nodes.machine.programs.wezterm.package.withPlugins [ chord ];
    in
    ''
      start_all()
      machine.wait_for_unit("multi-user.target")

      config = machine.succeed("cat /etc/xdg/wezterm/wezterm.lua")
      print(config)

      with subtest("generated config contains expected settings"):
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

      with subtest("plugin package is built correctly"):
          machine.succeed("test -f ${chord}/plugin/init.lua")

      with subtest("withPlugins exposes the plugin in share/wezterm/plugins"):
          machine.succeed("test -L ${weztermWithPlugins}/share/wezterm/plugins/chord")
          machine.succeed("test -f ${weztermWithPlugins}/share/wezterm/plugins/chord/plugin/init.lua")

      with subtest("plugin is integrated into the generated config"):
          assert 'wezterm.plugin.require("file://${chord}")' in config
          assert "apply_to_config(config)" in config

      with subtest("wezterm can load the generated configuration"):
          machine.succeed(
              "WEZTERM_CONFIG_FILE=/etc/xdg/wezterm/wezterm.lua "
              "wezterm --config-file /etc/xdg/wezterm/wezterm.lua show-keys --lua > /tmp/show-keys.lua"
          )
          machine.succeed("test -s /tmp/show-keys.lua")

      with subtest("wezterm is installed"):
          machine.succeed("command -v wezterm")
          machine.succeed("wezterm --version")

      with subtest("wezterm mux server modular service is running"):
          status, out = machine.execute("systemctl status wezterm-mux-server.service --no-pager")
          print(out)
          logs = machine.succeed("journalctl -u wezterm-mux-server.service --no-pager -n 200 || true")
          print(logs)
          # Verify the service is executable as intended (start it explicitly so the
          # test remains diagnostic even if target wiring differs).
          machine.succeed("systemctl start wezterm-mux-server.service")
          machine.wait_for_unit("wezterm-mux-server.service")
          machine.succeed("systemctl is-active --quiet wezterm-mux-server.service")
          machine.wait_until_succeeds("pgrep -af wezterm-mux-server")
    '';
}
