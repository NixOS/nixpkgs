{
  lib,
  fetchFromGitHub,
  rustPlatform,
  cmake,
  libGL,
  libinput,
  libxkbcommon,
  pkg-config,
  udev,
  wayland,
  libx11,
  libxcursor,
  libxrandr,
  libxi,
  versionCheckHook,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "stardust-xr-non-spatial-input";
  version = "0.53.0";

  src = fetchFromGitHub {
    owner = "stardustxr";
    repo = "non-spatial-input";
    tag = finalAttrs.version;
    hash = "sha256-H8ZPuGQdKe3KBemGzyUY9TlviSrNbOXjM+vV8jhGNOw=";
  };

  cargoHash = "sha256-9fGo7D+LqPQyYWr0maFzBL8QNaZvEikO1B2WQ8fE+Iw=";

  __structuredAttrs = true;
  nativeBuildInputs = [
    cmake
    pkg-config
  ];
  buildInputs = [
    libGL
    libinput
    libxkbcommon
    udev
    wayland
    libx11
    libxcursor
    libxrandr
    libxi
  ];
  nativeCheckInputs = [
    versionCheckHook
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Utilities that allow using non-spatial (e.g. keyboard and mouse) inputs in Stardust";
    homepage = "https://stardustxr.org";
    license = lib.licenses.mit;
    teams = with lib.teams; [ stardust-xr ];
    platforms = lib.platforms.unix;
  };
})
