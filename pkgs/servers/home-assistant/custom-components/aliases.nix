# Removed or renamed home-assistant custom components

lib: self: {
  # keep-sorted start case=no numeric=yes block=yes
  illuminance = lib.warnOnInstantiate "home-assistant-custom-components.illuminance is obsolete upstream and has been replaced by home-assistant-custom-components.solar_illuminance. It is a different integration with a different domain (solar_illuminance), so the Home Assistant config entry has to be migrated too." self.solar_illuminance; # Added 2026-12-20
  volkswagencarnet = throw "home-assistant-custom-lovelace-modules.volkswagencarnet has been removed because it is broken. See <https://github.com/robinostlund/homeassistant-volkswagencarnet/issues/989> for more details."; # Added 2026-11-06
  volvo_cars = throw "home-assistant-custom-components.volvo_cars has been removed because upstream archived it in favour of the official Home Assistant `volvo` integration; use `services.home-assistant.extraComponents = [ \"volvo\" ];` instead. See <https://github.com/thomasddn/ha-volvo-cars> for more details."; # Added 2026-12-07
  # keep-sorted end
}
