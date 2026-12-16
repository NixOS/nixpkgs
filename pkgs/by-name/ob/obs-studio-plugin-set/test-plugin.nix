{
  lib,
  runCommand,
  xvfb-run,
  mesa,
  wrapOBS,
  obs-studio,
}:

# Checks that OBS loads the plugin.
plugin:

let
  obs = wrapOBS.override { inherit obs-studio; } { plugins = [ plugin ]; };
in
runCommand "${plugin.name}-obs-studio-test"
  {
    nativeBuildInputs = [ xvfb-run ];
    meta.platforms = lib.platforms.linux;
  }
  ''
    export HOME=$(mktemp -d) XDG_CONFIG_HOME=$(mktemp -d)
    export __EGL_VENDOR_LIBRARY_FILENAMES=${mesa}/share/glvnd/egl_vendor.d/50_mesa.json

    xvfb-run timeout -k 10 -s INT 20 ${lib.getExe obs} --verbose --minimize-to-tray >obs.log 2>&1 || true
    cat obs.log

    grep 'module failed to open' obs.log && exit 1
    grep -E "Loading module: ($(cd ${plugin}/lib && ls obs-plugins/*.so obs-modules/plugins/*.so 2>/dev/null | xargs -n1 basename | paste -sd'|'))\$" obs.log

    touch $out
  ''
