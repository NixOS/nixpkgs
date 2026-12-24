# Removed or renamed home-assistant custom components

_self: {
  # keep-sorted start case=no numeric=yes block=yes
  volkswagencarnet = throw "home-assistant-custom-lovelace-modules.volkswagencarnet has been removed because it is broken. See <https://github.com/robinostlund/homeassistant-volkswagencarnet/issues/989> for more details."; # Added 2026-11-06
  volvo_cars = throw "home-assistant-custom-components.volvo_cars has been removed because upstream archived it in favour of the official Home Assistant `volvo` integration; use `services.home-assistant.extraComponents = [ \"volvo\" ];` instead. See <https://github.com/thomasddn/ha-volvo-cars> for more details."; # Added 2026-12-07
  # keep-sorted end
}
