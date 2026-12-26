{
  lib,
  stdenv,
  fetchzip,
  dos2unix,
  installShellFiles,
  ncurses,
  ntfs3g,
}:

let
  glibc = stdenv.cc.libc;
  gccUnwrapped = stdenv.cc.cc;
  gccDir = "${gccUnwrapped}/lib/gcc/${stdenv.hostPlatform.config}/${lib.getVersion gccUnwrapped}";
in

stdenv.mkDerivation (finalAttrs: {
  pname = "ultradefrag";
  version = "5.0.0AB.8";
  strictDeps = true;
  __structuredAttrs = true;

  src = fetchzip {
    url = "http://web.archive.org/web/20220418235325/http://jp-andre.pagesperso-orange.fr/${finalAttrs.pname}-${finalAttrs.version}.zip";
    hash = "sha256-ybVA1KVP+SdIKdH+RtoOuTmWyvmJBejPvsXr5yPGXSM=";
  };
  sourceRoot = "source/src";

  nativeBuildInputs = [
    dos2unix
    installShellFiles
  ];
  buildInputs = [
    ncurses
    ntfs3g
  ];

  prePatch = ''
    dos2unix \
    wincalls/wincalls.c \
    console/defrag.c
  '';
  patches = [
    ./fix-build.patch
    ./fix-format-message-return-value.patch
  ];

  makeFlags = [
    "LIB1=${glibc}/lib"
    "LIB2=${gccDir}"
    "NTFS=${lib.getDev ntfs3g}/include/ntfs-3g"
    "NTFSLIB=${lib.getLib ntfs3g}/lib/libntfs-3g.so"
  ];

  installPhase = ''
    installBin udefrag
    for f in man/*.man; do
      installManPage --name "$(basename "$f" .man).1" "$f"
    done
  '';

  meta = {
    description = "Powerful disk defragmentation tool for NTFS file systems";
    mainProgram = "udefrag";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [
      caoculus
    ];
  };
})
