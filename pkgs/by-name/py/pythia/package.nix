{
  lib,
  stdenv,
  bashNonInteractive,
  callPackage,
  fetchurl,
  boost,
  fastjet,
  fixDarwinDylibNames,
  hepmc2,
  lhapdf,
  rsync,
  zlib,
}:

let
  hepmc = hepmc2;
in

stdenv.mkDerivation (finalAttrs: {
  pname = "pythia";
  version = "8.317";

  src = fetchurl {
    url = "https://pythia.org/download/pythia83/pythia${
      builtins.replaceStrings [ "." ] [ "" ] finalAttrs.version
    }.tgz";
    hash = "sha256-GuVR0U2sSV3f5rNEeSA16+QQ/mxgBNRKM14Ozg50Wt8=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [ rsync ] ++ lib.optionals stdenv.hostPlatform.isDarwin [ fixDarwinDylibNames ];
  buildInputs = [
    bashNonInteractive # Shebangs of pythia8-config and runmains
    boost
    fastjet
    hepmc
    zlib
    lhapdf
  ];

  configureFlags = [
    "--enable-shared"
    "--with-lhapdf6=${lhapdf}"
  ]
  ++ (
    if lib.versions.major hepmc.version == "3" then
      [
        "--with-hepmc3=${hepmc}"
      ]
    else
      [
        "--with-hepmc2=${hepmc}"
      ]
  );

  enableParallelBuilding = true;

  # Pythia opens its plugins by file name alone, e.g. libpythia8lhapdf6.so
  # for the PDF sets of LHAPDF, so they are looked up on the run path of
  # libpythia8. The Makefile makes that "../lib:$(PREFIX_LIB)", which Mach-O
  # reads as one directory, and one that does not exist.
  postPatch = ''
    substituteInPlace Makefile \
      --replace-fail '-Wl,-rpath,../lib:$(PREFIX_LIB)' '-Wl,-rpath,$(PREFIX_LIB)'
  '';

  # On ELF, the fixup phase has shrunk the run path to the directories of the
  # libraries libpythia8 links, and its own directory is not one of them.
  postFixup = lib.optionalString stdenv.hostPlatform.isElf ''
    patchelf --add-rpath "$out/lib" "$out/lib/libpythia8.so"
  '';

  passthru.tests = callPackage ./tests.nix { pythia = finalAttrs.finalPackage; };

  meta = {
    description = "Program for the generation of high-energy physics events";
    mainProgram = "pythia8-config";
    license = lib.licenses.gpl2Only;
    homepage = "https://pythia.org";
    platforms = lib.platforms.unix;
    maintainers = with lib.maintainers; [ veprbl ];
  };
})
