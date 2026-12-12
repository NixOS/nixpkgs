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
  version = "0.2.1";

  src = fetchFromGitHub {
    owner = "saibotd";
    repo = "tp-auto-kbbl";
    rev = finalAttrs.version;
    hash = "sha256-3IGuL+VOMjtIhpROP47yYMvfBb9XjimRrhypTnCGUgw=";
  };

  cargoHash = "sha256-4fJqPxU6KrMn9aVlNhXphf5YlFDByEKUqJbVyxNXJyQ=";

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
