{
  lib,
  fetchFromGitHub,
  rustPlatform,
  dbus,
  pkg-config,
  openssl,
  libevdev,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "tp-auto-kbbl";
  version = "0.2.3";

  src = fetchFromGitHub {
    owner = "saibotd";
    repo = "tp-auto-kbbl";
    rev = finalAttrs.version;
    hash = "sha256-HIFVgH5tPjuFxDES1ESYvXx0ug6uGe4OGxh2YwpAARE=";
  };

  cargoHash = "sha256-NBNQI5Ir6WFzfWYpgO0rs5U7cIU9cAmcF0DnPYPZdK8=";

  nativeBuildInputs = [ pkg-config ];
  buildInputs = [
    dbus
    libevdev
    openssl
  ];

  meta = {
    description = "Auto toggle keyboard back-lighting on Thinkpads (and maybe other laptops) for Linux";
    homepage = "https://github.com/saibotd/tp-auto-kbbl";
    license = lib.licenses.mit;
    maintainers = [ ];
    platforms = lib.platforms.linux;
    mainProgram = "tp-auto-kbbl";
  };
})
