{
  lib,
  stdenv,
  fetchFromGitHub,

  # Native build inputs
  gi-docgen,
  gobject-introspection,
  installShellFiles,
  meson,
  ninja,
  pkg-config,
  buildPackages,

  # Build inputs
  expat,
  glib,
  libxml2,
  python3,

  # Optional dependencies
  cfitsio,
  cgif,
  fftw,
  imagemagick,
  lcms2,
  libarchive,
  libexif,
  libheif,
  libhwy,
  libimagequant,
  libjpeg,
  libjxl,
  libraw,
  librsvg,
  libpng,
  libtiff,
  libultrahdr,
  libwebp,
  matio,
  openexr,
  openjpeg,
  openslide,
  pango,
  poppler,
  withIntrospection ?
    lib.meta.availableOn stdenv.hostPlatform gobject-introspection
    && stdenv.hostPlatform.emulatorAvailable buildPackages,
  withDevDoc ?
    withIntrospection
    && !stdenv.hostPlatform.isFreeBSD
    && !(stdenv.hostPlatform.isRiscV && stdenv.hostPlatform.isLinux),

  # Check inputs
  bc,

  # passthru
  testers,
  nix-update-script,
  imaginary,
  versionCheckHook,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "vips";
  version = "8.19.0";

  __structuredAttrs = true;

  outputs = [
    "bin"
    "out"
    "man"
    "dev"
  ]
  ++ lib.optionals withDevDoc [ "devdoc" ];

  src = fetchFromGitHub {
    owner = "libvips";
    repo = "libvips";
    tag = "v${finalAttrs.version}";
    hash = "sha256-MewSnGtSq1WLfosLmZuaPaVgxe3cvpbLbj5ULmP1K9M=";
  };

  postPatch = ''
    patchShebangs .
  '';

  strictDeps = true;

  nativeBuildInputs = [
    installShellFiles
    meson
    ninja
    pkg-config
  ]
  ++ lib.optionals withIntrospection [
    gobject-introspection
  ]
  ++ lib.optionals withDevDoc [
    gi-docgen
    python3
  ];

  buildInputs = [
    glib
    libxml2
    expat
    (python3.withPackages (p: [ p.pycairo ]))

    # Optional dependencies
    cfitsio
    cgif
    fftw
    imagemagick
    lcms2
    libarchive
    libexif
    libheif
    libhwy
    libimagequant
    libjpeg
    libjxl
    libraw
    librsvg
    libpng
    libtiff
    libultrahdr
    libwebp
    matio
    openexr
    openjpeg
    openslide
    pango
    poppler
  ];

  # Required by .pc file
  propagatedBuildInputs = [
    glib
  ];

  mesonFlags = [
    (lib.mesonBool "deprecated" true)
    (lib.mesonEnable "pdfium" false)
    (lib.mesonEnable "nifti" false)
    (lib.mesonEnable "spng" false) # we want to use libpng
    (lib.mesonBool "examples" false)
    (lib.mesonEnable "introspection" withIntrospection)
  ]
  ++ lib.optional withDevDoc (lib.mesonBool "docs" true)
  ++ lib.optional (imagemagick == null) (lib.mesonEnable "magick" false);

  doCheck = true;
  nativeCheckInputs = [ bc ];

  postInstall = ''
    installShellCompletion --bash --name vips ../completions/vips-completion.bash
  '';

  postFixup = ''
    moveToOutput "share/doc" "$devdoc"
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru = {
    tests = {
      pkg-config = testers.hasPkgConfigModules {
        package = finalAttrs.finalPackage;
      };
      inherit imaginary;
    };
    updateScript = nix-update-script {
      extraArgs = [
        "--version-regex"
        "^v([0-9.]+)$"
      ];
    };
  };

  meta = {
    changelog = "https://github.com/libvips/libvips/blob/${finalAttrs.src.tag}/ChangeLog";
    homepage = "https://www.libvips.org/";
    description = "Image processing system for large images";
    license = lib.licenses.lgpl21Plus;
    maintainers = with lib.maintainers; [
      kovirobi
      anthonyroussel
    ];
    pkgConfigModules = [
      "vips"
      "vips-cpp"
    ];
    platforms = lib.platforms.unix;
    mainProgram = "vips";
  };
})
