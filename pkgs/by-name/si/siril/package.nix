{
  lib,
  stdenv,
  fetchFromGitLab,
  pkg-config,
  meson,
  ninja,
  cmake,
  git,
  criterion,
  gtk3,
  gtksourceview4,
  libconfig,
  gnuplot,
  opencv,
  python3,
  json-glib,
  fftwFloat,
  cfitsio,
  gsl,
  exiv2,
  librtprocess,
  wcslib,
  ffmpeg,
  libraw,
  libtiff,
  libpng,
  libgit2,
  libjpeg,
  libjxl,
  libheif,
  libxisf,
  ffms,
  wrapGAppsHook3,
  curl,
  yyjson,
  versionCheckHook,
  nix-update-script,
  # Additional Python packages to make available to Siril's runtime virtual
  # environment. Override with e.g.
  # `siril.override { extraPythonPackages = ps: [ ps.onnxruntime ps.torch ]; }`.
  extraPythonPackages ? (_: [ ]),
}:

let
  python = python3.withPackages (
    ps:
    (with ps; [
      numpy
      packaging
      pyqt6
      requests
    ])
    ++ extraPythonPackages ps
  );
in
stdenv.mkDerivation (finalAttrs: {
  pname = "siril";
  version = "1.4.6";

  src = fetchFromGitLab {
    owner = "free-astro";
    repo = "siril";
    tag = finalAttrs.version;
    hash = "sha256-LzApdTZTCGdsrWyiev9P1mR3fWN5D0jLI0jOeIX/fp4=";
  };

  patches = [
    # Refresh the bundled scripts path stored in the config file, as it
    # contains an absolute store path that changes on every update.
    ./refresh-bundled-scripts-path.patch
    # Create the Python venv with --system-site-packages so it can reuse the
    # interpreter's own numpy and other prebuilt binary modules, and rebuild
    # it when the selected interpreter (or its store path) changes.
    ./use-system-site-packages.patch
  ];

  nativeBuildInputs = [
    meson
    ninja
    cmake
    pkg-config
    git
    criterion
    wrapGAppsHook3
  ];

  buildInputs = [
    gtk3
    cfitsio
    gsl
    exiv2
    gnuplot
    gtksourceview4
    opencv
    fftwFloat
    librtprocess
    wcslib
    libconfig
    libraw
    libtiff
    libpng
    libgit2
    libjpeg
    libjxl
    libheif
    libxisf
    ffms
    ffmpeg
    json-glib
    curl
    yyjson
  ];

  propagatedBuildInputs = [ python ];

  # Necessary because project uses default build dir for flatpaks/snaps
  mesonBuildDir = "nixbld";

  preFixup = ''
    gappsWrapperArgs+=(--prefix PATH : ${lib.makeBinPath [ python ]})
  '';

  nativeInstallCheckInputs = [
    versionCheckHook
  ];
  doInstallCheck = true;

  passthru = {
    updateScript = nix-update-script { };
  };

  meta = {
    homepage = "https://www.siril.org/";
    description = "Astrophotographic image processing tool";
    license = lib.licenses.gpl3Plus;
    changelog = "https://gitlab.com/free-astro/siril/-/blob/HEAD/ChangeLog";
    maintainers = with lib.maintainers; [
      returntoreality
    ];
    platforms = lib.platforms.linux;
    mainProgram = "siril";
  };
})
