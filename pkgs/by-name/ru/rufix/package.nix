{
  lib,
  fetchFromGitHub,
  rustPlatform,
  pkg-config,
  cmake,
  wayland-protocols,
  wayland,
  libxkbcommon,
  libxcb,
  libx11,
  vulkan-loader,
  fontconfig,
  freetype,
  openssl,
  zstd,
  alsa-lib,
  glib,
  cdrtools,
  p7zip,
  wimlib,
  dosfstools,
}:

rustPlatform.buildRustPackage {
  pname = "rufix";
  version = "0.2.0";

  src = fetchFromGitHub {
    owner = "LarpEnterprises";
    repo = "rufix";
    rev = "v${version}";
    hash = "sha256-H49jFvA9/faK45AGhbvKwDlkzHoLp/Aoc6YnR7Yr8SE=";
  };

  cargoLock.lockFile = "${src}/Cargo.lock";

  nativeBuildInputs = [ pkg-config cmake wayland-protocols ];
  buildInputs = [
    wayland
    libxkbcommon
    libxcb
    libx11
    vulkan-loader
    fontconfig
    freetype
    openssl
    zstd
    alsa-lib
    glib
  ];

  nativeCheckInputs = [ cdrtools p7zip wimlib dosfstools ];

  postInstall = ''
    install -Dm644 $src/packaging/appimage/rufix.desktop \
      $out/share/applications/rufix.desktop
    for size in 512 256 128 64 48 32; do
      install -Dm644 $src/packaging/appimage/icons/rufix-$size.png \
        $out/share/icons/hicolor/\${size}x\${size}/apps/rufix.png
    done
  '';

  meta = {
    description = "Linux Rufus-like bootable Windows USB creator with unattended setup studio";
    homepage = "https://github.com/LarpEnterprises/rufix";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ wakitzinho ];
    mainProgram = "rufix";
    platforms = [ "x86_64-linux" ];
  };
}
