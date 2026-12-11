{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  xremap,

  withVariant ? "full",
}:
let
  variants = {
    full = {
      features = [ "full" ];
      descriptionSuffix = "full variant";
    };
    x11 = {
      suffix = "-x11";
      features = [ "x11" ];
      descriptionSuffix = "X11";
    };
    gnome = {
      suffix = "-gnome";
      features = [ "gnome" ];
      descriptionSuffix = "Gnome";
    };
    kde = {
      suffix = "-kde";
      features = [ "kde" ];
      descriptionSuffix = "KDE";
    };
    wlroots = {
      suffix = "-wlroots";
      features = [ "wlroots" ];
      descriptionSuffix = "wlroots";
    };
    hyprland = {
      suffix = "-hyprland";
      features = [ "hypr" ];
      descriptionSuffix = "Hyprland";
    };
    niri = {
      suffix = "-niri";
      features = [ "niri" ];
      descriptionSuffix = "Niri";
    };
    cosmic = {
      suffix = "-cosmic";
      features = [ "cosmic" ];
      descriptionSuffix = "Cosmic";
    };
    pantheon = {
      suffix = "-pantheon";
      features = [ "pantheon" ];
      descriptionSuffix = "Pantheon";
    };
    socket = {
      suffix = "-socket";
      features = [ "socket" ];
      descriptionSuffix = "Socket client";
    };
  };

  variant = variants.${withVariant} or null;
in
assert (
  lib.assertMsg (variant != null)
    "Unknown variant ${withVariant}: expected one of ${lib.concatStringsSep ", " (lib.attrNames variants)}"
);
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "xremap${variant.suffix or ""}";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0.15.20";
=======
<<<<<<< HEAD
  version = "0.15.20";
=======
  version = "0.15.21";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0.15.21";
=======
  version = "0.15.20";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "xremap";
    repo = "xremap";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-ZrHoxnm5R2dtxvIGlG49PW+pKlY5/dcVPcKfpratvGE=";
=======
<<<<<<< HEAD
    hash = "sha256-ZrHoxnm5R2dtxvIGlG49PW+pKlY5/dcVPcKfpratvGE=";
=======
    hash = "sha256-minzYC8jmC8zartB6JAFjwAZQdYcuvLCpNwO+YtdCRw=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-minzYC8jmC8zartB6JAFjwAZQdYcuvLCpNwO+YtdCRw=";
=======
    hash = "sha256-ZrHoxnm5R2dtxvIGlG49PW+pKlY5/dcVPcKfpratvGE=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  nativeBuildInputs = [ pkg-config ];

  buildNoDefaultFeatures = true;
  buildFeatures = variant.features;

<<<<<<< HEAD
<<<<<<< HEAD
  cargoHash = "sha256-p8EMQ98uqzTVHYkMr5Zt7QzQP+aUzk7UeUhcOHFB6tM=";
=======
<<<<<<< HEAD
  cargoHash = "sha256-p8EMQ98uqzTVHYkMr5Zt7QzQP+aUzk7UeUhcOHFB6tM=";
=======
  cargoHash = "sha256-sEx13d71Ru04QSAUfhltkyc0Xo1ZsKPET3LOZBYQQgk=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  cargoHash = "sha256-sEx13d71Ru04QSAUfhltkyc0Xo1ZsKPET3LOZBYQQgk=";
=======
  cargoHash = "sha256-p8EMQ98uqzTVHYkMr5Zt7QzQP+aUzk7UeUhcOHFB6tM=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  passthru = lib.mapAttrs (name: lib.const (xremap.override { withVariant = name; })) variants;

  meta = {
    description = "Key remapper for X11 and Wayland (${variant.descriptionSuffix} support)";
    homepage = "https://github.com/xremap/xremap";
    changelog = "https://github.com/xremap/xremap/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.mit;
    mainProgram = "xremap";
    maintainers = [ lib.maintainers.hakan-demirli ];
    platforms = lib.platforms.linux;
  };
})
