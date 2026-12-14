{
  lib,
  stdenv,
  fetchurl,
  fetchDebianPatch,
  autoreconfHook,
  pkg-config,
  perl,
  fontconfig,
  freetype,
  libxft,
  libxrender,
  libpng,
  zlib,
  libxext,
  libx11,
  libsm,
  libice,
  which,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "zoom";
  version = "1.1.5";

  src = fetchurl {
    url = "https://www.logicalshift.co.uk/unix/zoom/zoom-${finalAttrs.version}.tar.gz";
    hash = "sha256-8pZ/HAVV341K6QRDUC0UzzO2rGW2AvSZ++Pp445V27w=";
  };

  # Debian's patches: Xft fonts through pkg-config (the X core font zoom
  # otherwise needs is usually missing), anti-aliasing and crash fixes
  patches =
    map
      (
        patch:
        fetchDebianPatch {
          pname = "zoom-player";
          version = "1.1.5~dfsg";
          debianRevision = "6";
          patch = "${patch.name}.patch";
          inherit (patch) hash;
        }
      )
      [
        {
          name = "avoid-v6-set-colours-crash";
          hash = "sha256-GhEOrF6Lz20s88/d07UUcz8aFvL4Nus6lfShqFCWdy8=";
        }
        {
          name = "acinclude";
          hash = "sha256-m7HPpbD/UD/Sth1gQ4he7l45BdY5OjBH12SjGkG2d04=";
        }
        {
          name = "restore-return";
          hash = "sha256-MzfLie/6EObLrA8yFKqU2TmeXldR0I/3CuvGPRf1jB8=";
        }
        {
          name = "xft-pkg-config";
          hash = "sha256-m5u61BVtKMp92+LXUwT98IjIWb+H+izNdbQ5yPRJybA=";
        }
        {
          name = "enable-antialiasing";
          hash = "sha256-fpfn7On+sQHgil+PfJ9xBjsYTbGJyMlzUlaH0zO+huU=";
        }
        {
          name = "static-inline";
          hash = "sha256-ImR+cqYSBQRrcA3Eo3HEpZkbEGWQm2MF6NDwaulEnmM=";
        }
      ];

  nativeBuildInputs = [
    autoreconfHook
    perl
    pkg-config
    which
  ];

  buildInputs = [
    fontconfig
    freetype
    libice
    libpng
    libsm
    libx11
    libxext
    libxft
    libxrender
    zlib
  ];

  strictDeps = true;
  __structuredAttrs = true;
  enableParallelBuilding = true;

  meta = {
    homepage = "https://www.logicalshift.co.uk/unix/zoom/";
    description = "Player for Z-Code, TADS and HUGO stories or games";
    longDescription = ''
      Zoom is a player for Z-Code, TADS and HUGO stories or games. These are
      usually text adventures ('interactive fiction'), and were first created
      by Infocom with the Zork series of games. Throughout the 80's, Infocom
      released many interactive fiction stories before their ambitions to enter
      the database market finally brought them low.
    '';
    license = lib.licenses.gpl3;
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
    mainProgram = "zoom";
    maintainers = with lib.maintainers; [ iedame ];
  };
})
