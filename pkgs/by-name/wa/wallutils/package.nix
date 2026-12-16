{
  lib,
  buildGoModule,
  fetchFromGitHub,
  libx11,
  libxcursor,
  libxmu,
  libxpm,
  libheif,
  pkg-config,
  wayland,
  xbitmaps,
}:

buildGoModule (finalAttrs: {
  pname = "wallutils";
  version = "5.14.6";

  src = fetchFromGitHub {
    owner = "xyproto";
    repo = "wallutils";
    tag = "v${finalAttrs.version}";
    hash = "sha256-EP4JjIZgm3jzqULXg4NViN5IoHlNiHc5G/6Tw3H44B8=";
  };

  vendorHash = null;

  patches = [
    ./000-add-nixos-dirs-to-default-wallpapers.patch
  ];

  excludedPackages = [
    "./pkg/event/cmd" # Development tools
  ];

  nativeBuildInputs = [
    pkg-config
  ];

  buildInputs = [
    libx11
    libxcursor
    libxmu
    libxpm
    libheif
    wayland
    xbitmaps
  ];

  ldflags = [
    "-s"
    "-w"
  ];

  preCheck = ''
    export XDG_RUNTIME_DIR=$(mktemp -d)
  '';

  checkFlags =
    let
      skippedTests = [
        "TestClosest" # Requiring Wayland or X
        "TestEveryMinute" # Blocking
        "TestNewSimpleEvent" # Blocking
      ];
    in
    [ "-skip=^${builtins.concatStringsSep "$|^" skippedTests}$" ];

  meta = {
    description = "Utilities for handling monitors, resolutions, and (timed) wallpapers";
    inherit (finalAttrs.src.meta) homepage;
    license = lib.licenses.bsd3;
    maintainers = [ ];
    inherit (wayland.meta) platforms;
    badPlatforms = lib.platforms.darwin;
  };
})
