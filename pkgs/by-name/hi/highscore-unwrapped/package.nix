{
  lib,
  stdenv,
  fetchFromGitLab,
  blueprint-compiler,
  meson,
  ninja,
  pkg-config,
  vala,
  glib,
  gtk4,
  desktop-file-utils,
  itstool,
  python3,
  json-glib,
  libgee,
  libadwaita,
  libarchive,
  libglycin,
  libglycin-gtk4,
  libhighscore,
  libmanette,
  sqlite,
  libGL,
  libepoxy,
  vulkan-headers,
  vulkan-loader,
  gst_all_1,
  librsvg,
  libmirage,
  feedbackd,
  unstableGitUpdater,
}:

let
  libmanette-1-alpha = libmanette.overrideAttrs (prev: {
    version = "0.2.13-unstable-2026-09-17";
    src = fetchFromGitLab {
      domain = "gitlab.gnome.org";
      owner = "GNOME";
      repo = "libmanette";
      rev = "df135be41fd40d3f1cded6197eee6f52dd2779dd";
      hash = "sha256-okkjNwvecOgg9xtJAN+CuBUtHyunhBy8v/CALQ+C/R0=";
    };

    buildInputs = prev.buildInputs ++ [ libadwaita ];
  });
in
stdenv.mkDerivation (finalAttrs: {
  pname = "highscore-unwrapped";
  version = "0-unstable-2026-12-02";

  src = fetchFromGitLab {
    domain = "gitlab.gnome.org";
    owner = "World";
    repo = "highscore";
    rev = "82150dac67d38ec44737d2b7e0c8353dc711469e";
    hash = "sha256-VuCgTDbFgGhQ1mia2Rt8l8zY6tHGFaxYEv47/glDLJE=";
  };

  patches = [
    # Highscore finds cores under $out/lib/highscore/cores/
    # Allow the wrapper to override it with $HIGHSCORE_CORES_DIR
    ./cores-dir-from-envvar.patch
  ];

  postPatch = ''
    substituteInPlace meson.build --replace-fail \
      "run_command('git', 'rev-parse', '--short', 'HEAD', check: false).stdout().strip()" \
      "'${finalAttrs.src.rev}'"
  '';

  nativeBuildInputs = [
    blueprint-compiler
    meson
    ninja
    pkg-config
    vala
    glib # For glib-compile-resources
    gtk4 # For gtk4-update-icon-cache
    desktop-file-utils
    itstool
    # Used in build time, detected by meson
    (python3.withPackages (ps: [ ps.pygobject3 ]))
    # To prevent double wrapping, not wrapping it here
    # wrapGAppsHook4
  ];

  buildInputs = [
    glib
    libgee
    gtk4
    json-glib
    libadwaita
    libarchive
    libglycin
    libglycin-gtk4
    libhighscore
    libmanette-1-alpha
    sqlite
    libGL
    libepoxy
    vulkan-headers
    vulkan-loader
    gst_all_1.gstreamer
    gst_all_1.gst-plugins-base
    librsvg
    libmirage
    feedbackd
  ];

  passthru.updateScript = unstableGitUpdater {
    hardcodeZeroVersion = true;
  };

  meta = {
    description = "Rewrite of Highscore, formerly gnome-games";
    homepage = "https://gitlab.gnome.org/World/highscore/";
    license = lib.licenses.gpl3Plus;
    inherit (libhighscore.meta) maintainers platforms;
  };
})
