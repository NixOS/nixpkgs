# Adapted from upstream packaging: https://github.com/noctalia-dev/luciole/blob/v1.0.0/nix/package.nix
{
  lib,
  stdenv,
  fetchFromGitHub,
  meson,
  ninja,
  pkg-config,
  python3Minimal,
  wayland-scanner,
  wayland,
  wayland-protocols,
  libglvnd,
  libxkbcommon,
  freetype,
  fontconfig,
  cairo,
  glib,
  glib-networking,
  gsettings-desktop-schemas,
  shared-mime-info,
  curl,
  libxml2,
  pango,
  harfbuzz,
  libpng,
  libarchive,
  xz,
  acl,
  libwebp,
  librsvg,
  gdk-pixbuf,
  stb,
  ffmpeg,
  ffmpegthumbnailer,
  poppler-utils,
  _7zz,
  bat,
  nlohmann_json,
  tomlplusplus,
  autoAddDriverRunpath,
  wrapGAppsHook4,
  xdg-terminal-exec,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "luciole";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1.1.0";
=======
<<<<<<< HEAD
  version = "1.1.0";
=======
  version = "1.2.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.2.0";
=======
  version = "1.1.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "noctalia-dev";
    repo = "luciole";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-xAcx7kw0XKDF33/76PbunuN19CEMWNm08Wsde/cvU48=";
=======
<<<<<<< HEAD
    hash = "sha256-xAcx7kw0XKDF33/76PbunuN19CEMWNm08Wsde/cvU48=";
=======
    hash = "sha256-OrLo4gV0JF9kNYSeZpy0Vk8KW3YjuUJMsdZsdd/wTZQ=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-OrLo4gV0JF9kNYSeZpy0Vk8KW3YjuUJMsdZsdd/wTZQ=";
=======
    hash = "sha256-xAcx7kw0XKDF33/76PbunuN19CEMWNm08Wsde/cvU48=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  nativeBuildInputs = [
    meson
    ninja
    pkg-config
    python3Minimal
    wayland-scanner
    autoAddDriverRunpath
    wrapGAppsHook4
  ];

  buildInputs = [
    wayland
    wayland-protocols
    libglvnd
    libxkbcommon
    freetype
    fontconfig
    cairo
    glib
    curl
    libxml2
    pango
    harfbuzz
    libpng
    libarchive
    xz
    acl
    libwebp
    gdk-pixbuf
    librsvg
    stb
    nlohmann_json
    tomlplusplus
    glib-networking
    gsettings-desktop-schemas
    shared-mime-info
  ];

  mesonBuildType = "release";

  mesonFlags = [
    (lib.mesonBool "b_lto" false)
    (lib.mesonOption "tests" "disabled")
  ];

  preFixup = ''
    gappsWrapperArgs+=(
      --suffix PATH : "${
        lib.makeBinPath [
          xdg-terminal-exec
          ffmpeg
          ffmpegthumbnailer
          poppler-utils
          _7zz
          bat
        ]
      }"
    )
  '';

  meta = {
    description = "Native Wayland file manager using Noctalia rendering and controls";
    homepage = "https://github.com/noctalia-dev/luciole";
    changelog = "https://noctalia.dev/changelogs/luciole/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      cleboost
      pyrox0
    ];
    platforms = lib.platforms.linux;
    mainProgram = "luciole";
  };
})
