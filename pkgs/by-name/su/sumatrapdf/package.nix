# TODO some way to auto-update might be nice.

{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,

  cairo,
  curl,
  fontconfig,
  gdk-pixbuf,
  glib,
  libx11,
  libxcursor,
  libxext,
  libxi,
  libxrandr,
  openssl,
  pango,
}:

let
  pname = "sumatrapdf";
  version = "26.12.22";
  url = "https://www.sumatrapdfreader.org/dlng/linux/26.12.22/sumatrapdf-${version}-linux-x86_64.tar.xz";
  hash = "sha256-tpXL65FH0znonTl0QnFV2dLP6hZnfL8D+IecHKceSZY="; # lib.fakeHash;
in
stdenv.mkDerivation (finalAttrs: {
  inherit pname version;

  src = fetchurl {
    inherit url hash;
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    autoPatchelfHook
  ];

  buildInputs = [
    stdenv.cc.cc.lib

    cairo
    curl
    fontconfig
    gdk-pixbuf
    glib
    libx11
    libxcursor
    libxext
    libxi
    libxrandr
    openssl
    pango
  ];

  installPhase = ''
    runHook preInstall

    mkdir -p $out
    cp -r usr/. $out
    # find $out

    runHook postInstall
  '';

  meta = {
    description = "Fast, small and customizable multi-format (PDF, EPUB, DjVu, etc...) reader";
    homepage = "https://www.sumatrapdfreader.org/";
    license = with lib.licenses; [
      gpl3Only
      bsd3
    ];
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    maintainers = with lib.maintainers; [ marcodemayda ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "sumatrapdf";
  };
})
