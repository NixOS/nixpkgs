{
  stdenv,
  lib,
  fetchurl,
  bashNonInteractive,
  libdv,
  libjpeg,
  libpng,
  libx11,
  pkg-config,
  SDL,
  SDL_gfx,
  withMinimal ? true,
  testers,
}:

# TODO:
# - make dependencies optional
# - libpng-apng as alternative to libpng?
# - libxxf86dga support? checking for XF86DGAQueryExtension in -lXxf86dga... no

stdenv.mkDerivation (finalAttrs: {
  pname = "mjpegtools";
  version = "2.2.1";

  src = fetchurl {
    url = "mirror://sourceforge/mjpeg/mjpegtools-${finalAttrs.version}.tar.gz";
    hash = "sha256-sYBTbX2ZYLBeACOhl7ANyxAJKaSaq3HRnVX0obIQ9Jo=";
  };

  patches = [
    # Clang 16 defaults to C++17. `std::auto_ptr` has been removed from C++17,
    # and the `register` type class specifier is no longer allowed.
    ./c++-17-fixes.patch

    # Clang-19 errors out for dead code (in header) which accesses undefined
    # class members
    ./remove-subtract-and-union-debug.diff
  ];

  hardeningDisable = [ "format" ];

  nativeBuildInputs = [ pkg-config ];
  buildInputs = [
    bashNonInteractive
    libdv
    libjpeg
    libpng
  ]
  ++ lib.optionals (!withMinimal) [
    libx11
    SDL
    SDL_gfx
  ];

  strictDeps = true;

  configureFlags = [ "--without-gtk" ];

  env.NIX_CFLAGS_COMPILE = lib.optionalString (!withMinimal) "-I${lib.getDev SDL}/include/SDL";

  postPatch = ''
    sed -i -e '/ARCHFLAGS=/s:=.*:=:' configure
  ''
  # Only ppc64le baseline guarantees AltiVec, no configure option to disable it so just make checks never signal success.
  # AltiVec code also fails without disabling new compiler warnings:
  # quant_non_intra.c:72:42: error: initialization of '__vector unsigned short *' {aka '__vector(8) short unsigned int *'} from incompatible pointer type 'uint16_t *' {aka 'short unsigned int *'} [-Wincompatible-pointer-types]
  + lib.optionalString (!(stdenv.hostPlatform.isPower64 && stdenv.hostPlatform.isLittleEndian)) ''
    substituteInPlace configure \
      --replace-fail 'have_altivec=true' 'have_altivec=false'
  '';

  enableParallelBuilding = true;

  outputs = [
    "out"
    "lib"
  ];

  passthru.tests.pkg-config = testers.testMetaPkgConfig finalAttrs.finalPackage;

  __structuredAttrs = true;

  meta = {
    description = "Suite of programs for processing MPEG or MJPEG video";
    homepage = "http://mjpeg.sourceforge.net/";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.unix;
    maintainers = [ ];
    pkgConfigModules = [ "mjpegtools" ];
  };
})
