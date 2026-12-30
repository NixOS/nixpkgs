# Sway configuration expressed as structured Nix data.
# Rendered by write-sway.nix; the test checks it matches ./config exactly.
[
  {
    set = {
      name = "mod";
      value = "Mod4";
    };
  }
  {
    set = {
      name = "left";
      value = "h";
    };
  }
  {
    set = {
      name = "down";
      value = "j";
    };
  }
  {
    set = {
      name = "up";
      value = "k";
    };
  }
  {
    set = {
      name = "right";
      value = "l";
    };
  }
  {
    set = {
      name = "term";
      value = "wezterm";
    };
  }
  {
    set = {
      name = "menu";
      value = "wmenu-run";
    };
  }
  ""
  "# Schrift (größer/lesbarer für Tabs & Titelleisten)"
  { font = "pango:JetBrainsMono Nerd Font, Font Awesome 7 Free Solid 11"; }
  ""
  "# Hintergrund (optional anpassen oder weglassen, falls kein Bild vorhanden)"
  {
    output = {
      name = "eDP-1";
      bg = {
        color = "#1e1e2e";
        solid = true;
      };
    };
  }
  ""
  "# Background Wallpaper"
  {
    output = {
      name = "DP-1";
      bg = {
        image = "~/Pictures/faehrtenleser.png";
        mode = "fill";
      };
    };
  }
  {
    output = {
      name = "eDP-1";
      bg = {
        image = "~/Pictures/Calypso.jpg";
        mode = "fill";
      };
    };
  }
  {
    output = {
      name = "eDP-1";
      allow_tearing = true;
    };
  }
  ""
  "# Idle & Lock (mit installierten Paketen swayidle + swaylock)"
  "#exec swayidle -w \\"
  "#         timeout 300 'swaylock -f -c 000000' \\"
  "#         timeout 600 'swaymsg \"output * power off\"' resume 'swaymsg \"output * power on\"' \\"
  "#         before-sleep 'swaylock -f -c 000000'"
  ""
  "# Eingabegeräte"
  {
    input = {
      criteria = "type:touchpad";
      settings = [
        { dwt = "enabled"; }
        { tap = "enabled"; }
        { natural_scroll = "enabled"; }
        { middle_emulation = "enabled"; }
      ];
    };
  }
  ""
  {
    input = {
      criteria = "type:keyboard";
      settings = [
        { xkb_layout = ''"eu"''; }
        { repeat_delay = "300"; }
        { repeat_rate = "30"; }
      ];
    };
  }
  ""
  {
    input = {
      criteria = "type:touch";
      settings = [
        { map_to_output = "eDP-1"; }
      ];
    };
  }
  ""
  {
    input = {
      criteria = ''"10248:4117:FTS3528:00_2808:1015"'';
      settings = [
        { map_to_output = "eDP-1"; }
      ];
    };
  }
  ""
  ""
  "# Start the on-screen keyboard hidden; the touch watcher shows it on TOUCH_DOWN."
  { exec_always = "sh -c 'pkill -x wvkbd-mobintl 2>/dev/null; exec wvkbd-mobintl --hidden -L 300'"; }
  { exec_always = "sh -c 'pkill -x libinput 2>/dev/null; exec wvkbd-touch'"; }
  "# Move each new window to the next empty workspace (one app per workspace)."
  { exec_always = "next-empty-workspace"; }
  "# Manual toggle (useful for non-touch input)."
  {
    bindsym = {
      flags = [ "--no-repeat" ];
      combo = "$mod+F12";
      command = "exec pkill -SIGRTMIN -x wvkbd-mobintl";
    };
  }
  ""
  "# Basis-Shortcuts"
  {
    bindsym = {
      combo = "$mod+Return";
      command = "exec $term";
    };
  }
  {
    bindsym = {
      combo = "$mod+Shift+q";
      command = "kill";
    };
  }
  {
    bindsym = {
      combo = "$mod+d";
      command = "exec $menu";
    };
  }
  {
    floating_modifier = {
      modifier = "$mod";
      mode = "normal";
    };
  }
  {
    bindsym = {
      combo = "$mod+Shift+c";
      command = "reload";
    };
  }
  {
    bindsym = {
      combo = "$mod+Shift+e";
      command = "exec swaynag -t warning -m 'Exit sway?' -B 'Yes, exit sway' 'swaymsg exit'";
    };
  }
  ""
  "# ============================================================"
  "# Steam Deck: Jump back to Gamescope-Session (Gaming Mode)"
  "# ============================================================"
  "# Manual switch (Steam button). Starts gamescope on TTY1; the systemd"
  "# conflict stops sway-tty.service (and thus this Sway session) automatically."
  "# NOTE: On Steam Deck lizard mode the Steam button emits Super_L (same keysym"
  "# as Mod4). Binding it alone conflicts with $mod combos; --release mitigates"
  "# but may still trigger after mod shortcuts. Use `wev` to confirm the keysym."
  {
    bindsym = {
      combo = "F13";
      command = "exec systemctl start --no-block gamescope-tty.service";
    };
  }
  ""
  "# Auto-prompt when a Steam game window appears (XWayland / Proton)."
  {
    for_window = {
      criteria = ''[class="^steam_app_.*"]'';
      command = "exec swaynag -t warning \\\n    -m 'Steam-Spiel erkannt – zur Gamescope-Session wechseln?' \\\n    -B 'Ja, wechseln' 'systemctl start --no-block gamescope-tty.service'";
    };
  }
  ""
  {
    for_window = {
      criteria = ''[app_id="org.wezfurlong.wezterm"]'';
      command = "border none";
    };
  }
  ""
  "# Fokus & Verschieben"
  {
    bindsym = {
      combo = "$mod+Left";
      command = "focus left";
    };
  }
  {
    bindsym = {
      combo = "$mod+Down";
      command = "focus down";
    };
  }
  {
    bindsym = {
      combo = "$mod+Up";
      command = "focus up";
    };
  }
  {
    bindsym = {
      combo = "$mod+Right";
      command = "focus right";
    };
  }
  ""
  {
    bindsym = {
      combo = "$mod+Shift+Left";
      command = "move left";
    };
  }
  {
    bindsym = {
      combo = "$mod+Shift+Down";
      command = "move down";
    };
  }
  {
    bindsym = {
      combo = "$mod+Shift+Up";
      command = "move up";
    };
  }
  {
    bindsym = {
      combo = "$mod+Shift+Right";
      command = "move right";
    };
  }
  ""
  "# Workspaces"
  {
    bindsym = {
      combo = "$mod+1";
      command = "workspace number 1";
    };
  }
  {
    bindsym = {
      combo = "$mod+2";
      command = "workspace number 2";
    };
  }
  {
    bindsym = {
      combo = "$mod+3";
      command = "workspace number 3";
    };
  }
  {
    bindsym = {
      combo = "$mod+4";
      command = "workspace number 4";
    };
  }
  {
    bindsym = {
      combo = "$mod+5";
      command = "workspace number 5";
    };
  }
  {
    bindsym = {
      combo = "$mod+6";
      command = "workspace number 6";
    };
  }
  {
    bindsym = {
      combo = "$mod+7";
      command = "workspace number 7";
    };
  }
  {
    bindsym = {
      combo = "$mod+8";
      command = "workspace number 8";
    };
  }
  {
    bindsym = {
      combo = "$mod+9";
      command = "workspace number 9";
    };
  }
  {
    bindsym = {
      combo = "$mod+0";
      command = "workspace number 10";
    };
  }
  ""
  {
    bindsym = {
      combo = "$mod+Shift+1";
      command = "move container to workspace number 1";
    };
  }
  {
    bindsym = {
      combo = "$mod+Shift+2";
      command = "move container to workspace number 2";
    };
  }
  {
    bindsym = {
      combo = "$mod+Shift+3";
      command = "move container to workspace number 3";
    };
  }
  {
    bindsym = {
      combo = "$mod+Shift+4";
      command = "move container to workspace number 4";
    };
  }
  {
    bindsym = {
      combo = "$mod+Shift+5";
      command = "move container to workspace number 5";
    };
  }
  {
    bindsym = {
      combo = "$mod+Shift+6";
      command = "move container to workspace number 6";
    };
  }
  {
    bindsym = {
      combo = "$mod+Shift+7";
      command = "move container to workspace number 7";
    };
  }
  {
    bindsym = {
      combo = "$mod+Shift+8";
      command = "move container to workspace number 8";
    };
  }
  {
    bindsym = {
      combo = "$mod+Shift+9";
      command = "move container to workspace number 9";
    };
  }
  {
    bindsym = {
      combo = "$mod+Shift+0";
      command = "move container to workspace number 10";
    };
  }
  ""
  "# Layout"
  {
    bindsym = {
      combo = "$mod+b";
      command = "splith";
    };
  }
  {
    bindsym = {
      combo = "$mod+v";
      command = "splitv";
    };
  }
  {
    bindsym = {
      combo = "$mod+s";
      command = "layout stacking";
    };
  }
  {
    bindsym = {
      combo = "$mod+w";
      command = "layout tabbed";
    };
  }
  {
    bindsym = {
      combo = "$mod+e";
      command = "layout toggle split";
    };
  }
  {
    bindsym = {
      combo = "$mod+f";
      command = "fullscreen";
    };
  }
  {
    bindsym = {
      combo = "$mod+Shift+space";
      command = "floating toggle";
    };
  }
  {
    bindsym = {
      combo = "$mod+space";
      command = "focus mode_toggle";
    };
  }
  {
    bindsym = {
      combo = "$mod+a";
      command = "focus parent";
    };
  }
  ""
  "# Resize"
  {
    mode = {
      name = "resize";
      body = [
        {
          bindsym = {
            combo = "$left";
            command = "resize shrink width 10px";
          };
        }
        {
          bindsym = {
            combo = "$down";
            command = "resize grow height 10px";
          };
        }
        {
          bindsym = {
            combo = "$up";
            command = "resize shrink height 10px";
          };
        }
        {
          bindsym = {
            combo = "$right";
            command = "resize grow width 10px";
          };
        }
        {
          bindsym = {
            combo = "Left";
            command = "resize shrink width 10px";
          };
        }
        {
          bindsym = {
            combo = "Down";
            command = "resize grow height 10px";
          };
        }
        {
          bindsym = {
            combo = "Up";
            command = "resize shrink height 10px";
          };
        }
        {
          bindsym = {
            combo = "Right";
            command = "resize grow width 10px";
          };
        }
        {
          bindsym = {
            combo = "Return";
            command = ''mode "default"'';
          };
        }
        {
          bindsym = {
            combo = "Escape";
            command = ''mode "default"'';
          };
        }
      ];
    };
  }
  {
    bindsym = {
      combo = "$mod+r";
      command = ''mode "resize"'';
    };
  }
  ""
  "# Audio, Helligkeit, Screenshot"
  {
    bindsym = {
      flags = [ "--locked" ];
      combo = "XF86AudioMute";
      command = "exec wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
    };
  }
  {
    bindsym = {
      flags = [ "--locked" ];
      combo = "XF86AudioLowerVolume";
      command = "exec wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-";
    };
  }
  {
    bindsym = {
      flags = [ "--locked" ];
      combo = "XF86AudioRaiseVolume";
      command = "exec wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+";
    };
  }
  {
    bindsym = {
      flags = [ "--locked" ];
      combo = "XF86AudioMicMute";
      command = "exec wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle";
    };
  }
  ""
  {
    bindsym = {
      flags = [ "--locked" ];
      combo = "XF86AudioPlay";
      command = "exec playerctl play-pause";
    };
  }
  {
    bindsym = {
      flags = [ "--locked" ];
      combo = "XF86AudioPause";
      command = "exec playerctl play-pause";
    };
  }
  {
    bindsym = {
      flags = [ "--locked" ];
      combo = "XF86AudioPrev";
      command = "exec playerctl previous";
    };
  }
  {
    bindsym = {
      flags = [ "--locked" ];
      combo = "XF86AudioNext";
      command = "exec playerctl next";
    };
  }
  {
    bindsym = {
      flags = [ "--locked" ];
      combo = "XF86AudioStop";
      command = "exec playerctl stop";
    };
  }
  ""
  {
    bindsym = {
      flags = [ "--locked" ];
      combo = "XF86MonBrightnessDown";
      command = "exec brightnessctl set 5%-";
    };
  }
  {
    bindsym = {
      flags = [ "--locked" ];
      combo = "XF86MonBrightnessUp";
      command = "exec brightnessctl set 5%+";
    };
  }
  ""
  {
    bindsym = {
      combo = "Print";
      command = "exec grim ~/Pictures/grim-$(date +%Y%m%d-%H%M%S).png";
    };
  }
  ""
  "# Fenster & Tabs (größere, schönere Titelleisten)"
  { default_border = "pixel 2"; }
  { default_floating_border = "pixel 2"; }
  { smart_borders = "on"; }
  { smart_gaps = "on"; }
  { gaps = "inner 6"; }
  { gaps = "outer 2"; }
  { titlebar_padding = "10 6"; }
  { title_align = "center"; }
  ""
  "# Farben (Catppuccin Mocha-ish, passend zum Hintergrund)"
  "# class                 border  bground text    indicator child_border"
  {
    "client.focused" = {
      border = "#89b4fa";
      background = "#313244";
      text = "#cdd6f4";
      indicator = "#89b4fa";
      child_border = "#89b4fa";
    };
  }
  {
    "client.focused_inactive" = {
      border = "#45475a";
      background = "#1e1e2e";
      text = "#bac2de";
      indicator = "#45475a";
      child_border = "#45475a";
    };
  }
  {
    "client.unfocused" = {
      border = "#313244";
      background = "#1e1e2e";
      text = "#6c7086";
      indicator = "#313244";
      child_border = "#313244";
    };
  }
  {
    "client.urgent" = {
      border = "#f38ba8";
      background = "#f38ba8";
      text = "#1e1e2e";
      indicator = "#f38ba8";
      child_border = "#f38ba8";
    };
  }
  {
    "client.placeholder" = {
      border = "#1e1e2e";
      background = "#1e1e2e";
      text = "#cdd6f4";
      indicator = "#1e1e2e";
      child_border = "#313244";
    };
  }
  ""
  "# Statusleiste"
  {
    bar = {
      body = [
        { position = "top"; }
        { height = "28"; }
        { status_command = "sway-status"; }
        { separator_symbol = ''" "''; }
        { font = "pango:JetBrainsMono Nerd Font, Font Awesome 7 Free Solid 10"; }
        {
          colors = [
            { statusline = "#cdd6f4"; }
            { background = "#1e1e2ee6"; }
            { separator = "#585b70"; }
            {
              focused_workspace = {
                border = "#89b4fa";
                background = "#89b4fa";
                text = "#1e1e2e";
              };
            }
            {
              active_workspace = {
                border = "#45475a";
                background = "#45475a";
                text = "#cdd6f4";
              };
            }
            {
              inactive_workspace = {
                border = "#1e1e2e";
                background = "#1e1e2e";
                text = "#a6adc8";
              };
            }
            {
              urgent_workspace = {
                border = "#f38ba8";
                background = "#f38ba8";
                text = "#1e1e2e";
              };
            }
            {
              binding_mode = {
                border = "#f9e2af";
                background = "#f9e2af";
                text = "#1e1e2e";
              };
            }
          ];
        }
      ];
    };
  }
]
