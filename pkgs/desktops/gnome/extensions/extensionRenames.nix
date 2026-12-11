# A list of UUIDs that have the same pname and we need to rename them
# MAINTENANCE:
# - Every item from ./collisions.json (for the respective Shell version) should have an entry in here
# - Set the value to `null` for filtering (duplicate or unmaintained extensions)
# - Sort the entries in order of appearance in the collisions.json
# - Preserve the name of the original extension by checking the diff of ./extensions.json
{
  "Applications_Menu@rmy.pobox.com" = "frippery-applications-menu";
  "apps-menu@gnome-shell-extensions.gcampax.github.com" = "applications-menu";

  "autoselectheadset@josephlbarnett.github.com" = "auto-select-headset";
  "autoselectheadset@Anduril97.github.com" = "auto-select-headset-2";

  "battery-time@eetumos.github.com" = "battery-time-3";
  "batterytime@typeof.pw" = "battery-time-2";
  "batime@martin.zurowietz.de" = "battery-time";

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
  "bluetooth-battery@gra4ev" = "bluetooth-battery-2";
  "bluetooth-battery@michalw.github.com" = "bluetooth-battery";

>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  "bluetooth-battery@gra4ev" = "bluetooth-battery-2";
  "bluetooth-battery@michalw.github.com" = "bluetooth-battery";

=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  "clipboard-history@alexsaveau.dev" = "clipboard-history";
  "clipboard-history@Diyar1877" = "clipboard-history-2";
  "clipboard-history@manouchehr" = "clipboard-history-3";

  "clipboard-line-cleaner@example.com" = "clipboard-line-cleaner";
  "clipboard-line-cleaner@epiphanius.github.io" = "clipboard-line-cleaner-2";

  "pomodoro@lsbcodes" = "focus-timer";
  "focus-timer@focustimerhq.github.io" = "focus-timer-2";

  "FuzzyClock@johngoetz" = "fuzzy-clock";
  "FuzzyClock@fire-man-x" = "fuzzy-clock-3"; # '-3' preserves backwards compatibility

<<<<<<< HEAD
<<<<<<< HEAD
  "InternetSpeedMeter@alshakib.dev" = "internet-speed-meter";
  "speed-meter@mojahid.lunecode.com" = "internet-speed-meter-2";

=======
<<<<<<< HEAD
  "InternetSpeedMeter@alshakib.dev" = "internet-speed-meter";
  "speed-meter@mojahid.lunecode.com" = "internet-speed-meter-2";

=======
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  "InternetSpeedMeter@alshakib.dev" = "internet-speed-meter";
  "speed-meter@mojahid.lunecode.com" = "internet-speed-meter-2";

>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  "lid-switch@dutaahmad" = "lid-switch";
  "lid-switch@dhyandevp" = "lid-switch-2";

  "memento-mori@paveloom" = "memento-mori";
  "memento-mori@vedeshpadal" = "memento-mori-2";

  "nepali-date@biplab" = "nepali-calendar";
  "nepali-calendar-gs-extension@subashghimire.info.np" = "nepali-calendar-2";

  "netspeed@alynx.one" = "net-speed";
  "netspeed@shivamksharma.github.io" = "net-speed-2";

  "night-light-toggle@egoistpizza.github.com" = "night-light-toggle";
  "nightlighttoggle@sam" = "night-light-toggle-2";
  "night-light-toggle@shivamksharma.github.io" = "night-light-toggle-3";

  "overviewbackground@github.com.orbitcorrection" = "overview-background";
  "overview-background@github.com.sunnyyangyangyang" = "overview-background-2";

  "panel-workspace-scroll@polymeilex.github.io" = "panel-workspace-scroll";
  "panel-scroll@taygun86" = "panel-workspace-scroll-2";

  "persian-calendar@iamrezamousavi.gmail.com" = "persian-calendar-2";
  "PersianCalendar@oxygenws.com" = "persian-calendar";

  "power-menu@e6ad2020" = "power-menu";
  "power-menu@dodog.github.io" = "power-menu-2";

  "ProxySwitcher@flannaghan.com" = "proxy-switcher";
  "proxy-switcher@seydef" = "proxy-switcher-2";

  "public-ip-address@fire-man-x" = "public-ip-address";
  "public-ip-address@theophilediot.github.io" = "public-ip-address-2";

  "system-monitor@gnome-shell-extensions.gcampax.github.com" = "system-monitor";
  "System_Monitor@bghome.gmail.com" = "system-monitor-2";
  "sysmonitor@talhasiddique7" = "system-monitor-4";

  "system-monitor-panel@naimur" = "system-monitor-panel";
  "system-monitor-panel@gnome-shell-extensions" = "system-monitor-panel-2";

  "system-rpg@conan513" = "systemquest";
  "system-rpg@gnome-rpg.local" = "systemquest-2";

  "text-extractor@aditya190803" = "text-extractor";
  "text-extractor@imshaaz21.github.com" = "ocr-text-extractor";

  "workspace-wallpapers@jonathan.aljl.eu" = "workspace-wallpapers";
  "workspace-wallpapers@ero" = "workspace-wallpapers-2";

  # ############################################################################
  # These extensions no longer collide. We preserve the old attribute name for backwards compatibility.
  "floatingDock@sun.wxg@gmail.com" = "floating-dock-2";
  "true-color-window-invert@lynet101" = "true-color-window-invert";
  "volume_scroller@francislavoie.github.io" = "volume-scroller-2";
  "openweather-extension@penguin-teal.github.io" = "openweather-refined";
  "fullscreen-to-empty-workspace2@corgijan.dev" = "fullscreen-to-empty-workspace-2";
  "power-profile@fthx" = "power-profile-indicator-2";
  "mouse-follows-focus@crisidev.org" = "mouse-follows-focus-2";
  "lockkeys@vaina.lt" = "lock-keys-2";

  # ############################################################################
  # Overrides for extensions that were manually packaged in the past but are gradually
  # being replaced by automatic packaging where possible.
  #
  # The manually packaged ones:
  "EasyScreenCast@iacopodeenosee.gmail.com" = "easyScreenCast"; # extensionPortalSlug is "easyscreencast"
  "gnome-fuzzy-app-search@gnome-shell-extensions.Czarlie.gitlab.com" = "fuzzy-app-search"; # extensionPortalSlug is "gnome-fuzzy-app-search"
  # These extensions are automatically packaged at the moment. We preserve the old attribute name
  # for backwards compatibility.
  "appindicatorsupport@rgcjonas.gmail.com" = "appindicator"; # extensionPortalSlug is "appindicator-support"
  "drawOnYourScreen@abakkk.framagit.org" = "draw-on-your-screen"; # extensionPortalSlug is "draw-on-you-screen"
  "timepp@zagortenay333" = "timepp"; # extensionPortalSlug is "time"
  "windowIsReady_Remover@nunofarruca@gmail.com" = "window-is-ready-remover"; # extensionPortalSlug is "window-is-ready-notification-remover"
}
