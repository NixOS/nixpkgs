{
  lib,
  rustPlatform,
  fetchFromCodeberg,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "inhibridge";
  version = "0.4.1";

  src = fetchFromCodeberg {
    owner = "Scrumplex";
    repo = "inhibridge";
    rev = finalAttrs.version;
    hash = "sha256-uHtgHittHg7MdVif+LJgCZkFjMQ4Hc6Fs167YZAKnas=";
  };

  cargoHash = "sha256-xJLESZVnAmarMAsNM4gHgidD9knJIml4hPo+9Qr6tPA=";

  meta = {
    homepage = "https://codeberg.org/Scrumplex/inhibridge";
    description = "Simple daemon that bridges freedesktop.org ScreenSaver inhibitions to systemd-inhibit";
    platforms = lib.platforms.linux;
    license = lib.licenses.agpl3Plus;
    maintainers = with lib.maintainers; [ Scrumplex ];
    mainProgram = "inhibridge";
  };
})
