{
  stdenv,
  lib,
  fetchFromGitHub,
  autoreconfHook,
  pkg-config,
  libcap,
  ncurses,
  jansson,
  versionCheckHook,
  withGtk ? false,
  gtk3,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "mtr${lib.optionalString withGtk "-gui"}";
  version = "0.96";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "traviscross";
    repo = "mtr";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Oit0jEm1g+jYCIoTak/mcdlF14GDkDOAWKmX2mYw30M=";
  };

  # we need this before autoreconfHook does its thing
  postPatch = ''
    echo ${finalAttrs.version} > .tarball-version
  '';

  # and this after autoreconfHook has generated Makefile.in
  preConfigure = ''
    substituteInPlace Makefile.in \
      --replace ' install-exec-hook' ""
  '';

  configureFlags = lib.optional (!withGtk) "--without-gtk";

  nativeBuildInputs = [
    autoreconfHook
    pkg-config
  ];

  buildInputs = [
    ncurses
    jansson
  ]
  ++ lib.optional withGtk gtk3
  ++ lib.optional stdenv.hostPlatform.isLinux libcap;

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  enableParallelBuilding = true;

  outputs = [
    "out"
    "man"
  ];

  meta = {
    description = "Network diagnostics tool";
    homepage = "https://www.bitwizard.nl/mtr/";
    license = lib.licenses.gpl2Only;
    maintainers = with lib.maintainers; [
      koral
      raskin
      globin
      ryan4yin
    ];
    mainProgram = "mtr";
    platforms = lib.platforms.unix;
  };
})
