{
  lib,
  stdenv,
  fetchFromGitHub,

  meson,
  ninja,
  pkg-config,
  wayland-scanner,

  bashNonInteractive,
  cairo,
  fontconfig,
  freetype,
  glib,
  libGL,
  libjxl,
  librsvg,
  libwebp,
  libxkbcommon,
  libxml2,
  nlohmann_json,
  pango,
  stb,
  tomlplusplus,
  wayland,
  wayland-protocols,
  wlroots_0_20,

  versionCheckHook,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "noctalia-greeter";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1.7.2";
=======
<<<<<<< HEAD
  version = "1.7.2";
=======
  version = "1.7.3";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.7.3";
=======
  version = "1.7.2";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "noctalia-dev";
    repo = "noctalia-greeter";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-Hjn3k+JTBRZ7vXgnxw2tZkDrAMn65BHLzw8M1KjBKxM=";
=======
<<<<<<< HEAD
    hash = "sha256-Hjn3k+JTBRZ7vXgnxw2tZkDrAMn65BHLzw8M1KjBKxM=";
=======
    hash = "sha256-Q6zDDUanMwSYgIL3VQfwHMN7pnUv/VYac1R3uCHFVYo=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-Q6zDDUanMwSYgIL3VQfwHMN7pnUv/VYac1R3uCHFVYo=";
=======
    hash = "sha256-Hjn3k+JTBRZ7vXgnxw2tZkDrAMn65BHLzw8M1KjBKxM=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  nativeBuildInputs = [
    meson
    ninja
    pkg-config
    wayland-scanner
  ];

  buildInputs = [
    bashNonInteractive
    cairo
    fontconfig
    freetype
    glib
    libGL
    libjxl
    librsvg
    libwebp
    libxkbcommon
    libxml2
    nlohmann_json
    pango
    stb
    tomlplusplus
    wayland
    wayland-protocols
    wlroots_0_20
  ];

  doInstallCheck = stdenv.buildPlatform.canExecute stdenv.hostPlatform;
  versionCheckProgram = "${placeholder "out"}/bin/noctalia-greeter";
  nativeInstallCheckInputs = [
    versionCheckHook
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "`greetd` greeter for Noctalia";
    homepage = "https://github.com/noctalia-dev/noctalia-greeter";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      dtomvan
      pyrox0
      samiser
      spacedentist
    ];
    mainProgram = "noctalia-greeter-session";
    platforms = lib.platforms.linux;
  };
})
