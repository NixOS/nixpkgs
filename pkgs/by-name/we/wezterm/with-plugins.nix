{
  lib,
  symlinkJoin,
  wezterm,
  plugins ? [ ],
}:
/*
  `plugins`
   :  A list of wezterm plugins to install alongside wezterm. For example:

      ~~~
      pkgs.wezterm.withPlugins [
        pkgs.weztermPlugins.chord
      ]
      ~~~

      Plugins are symlinked into `$out/share/wezterm/plugins/` and are also
      available via `passthru.plugins`. Use `programs.wezterm.plugins` to load
      them declaratively in the generated wezterm configuration.
*/
symlinkJoin {
  name = "${wezterm.pname}-with-plugins-${wezterm.version}";

  paths = [ wezterm ];

  postBuild = ''
    mkdir -p $out/share/wezterm/plugins
    ${lib.concatMapStringsSep "\n" (p: ''
      ln -s ${p} $out/share/wezterm/plugins/${lib.getName p}
    '') plugins}
  '';

  passthru = {
    inherit plugins wezterm;
  };

  meta = removeAttrs wezterm.meta [
    "name"
    "outputsToInstall"
    "position"
  ];
}
