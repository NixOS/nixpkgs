{
  lib,
  stdenv,
  buildPackages,
  fetchurl,
  pkg-config,
  libxml2,
  wrapGAppsHook3,
  gtk3-x11,
  libxt,
  libxtst,
  libxpm,
  libx11,
  libxext,
  libxinerama,
  xorgproto,
  libxkbcommon,
  gsl,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "xsnow";
  version = "3.9.10";

  src = fetchurl {
    url = "https://ratrabbit.nl/downloads/xsnow/xsnow-${finalAttrs.version}.tar.gz";
    sha256 = "sha256-f8X21xtdN6qbiDAeZJzNW73yJrQi/6dkHz4vbInwCiE=";
  };

  # configure's AX_PROG_CC_FOR_BUILD otherwise picks an unwrapped
  # <system>-gcc on aarch64-linux that cannot link
  depsBuildBuild = [ buildPackages.stdenv.cc ];

  nativeBuildInputs = [
    pkg-config
    # The default gtk3 on darwin has no X11 backend
    (wrapGAppsHook3.override { gtk3 = gtk3-x11; })
  ];
  buildInputs = [
    gtk3-x11
    libxkbcommon
    libxml2
    gsl
    libx11
    libxext
    libxinerama
    libxpm
    libxt
    libxtst
    xorgproto
  ];

  # The bundled xdo.c sets _XOPEN_SOURCE, which hides strdup on darwin
  env.NIX_CFLAGS_COMPILE = lib.optionalString stdenv.hostPlatform.isDarwin "-D_DARWIN_C_SOURCE";

  makeFlags = [ "gamesdir=$(out)/bin" ];

  enableParallelBuilding = true;

  meta = {
    description = "X-windows application that will let it snow on the root, in between and on windows";
    mainProgram = "xsnow";
    homepage = "https://ratrabbit.nl/ratrabbit/xsnow/";
    changelog = "https://ratrabbit.nl/ratrabbit/xsnow/changelog/index.html";
    downloadPage = "https://ratrabbit.nl/ratrabbit/xsnow/downloads/index.html";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [
      robberer
      griffi-gh
    ];
    platforms = lib.platforms.unix;
  };
})
