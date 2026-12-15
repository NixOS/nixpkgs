{
  lib,
  stdenv,
  fetchFromGitHub,
  pkg-config,
  cairo,
  pango,
  libx11,
  libxcomposite,
  autoconf,
  automake,
  fixDarwinDylibNames,
}:

stdenv.mkDerivation (finalAttrs: {
  version = "0.2.7-9-g177589f";
  pname = "libaosd";

  src = fetchFromGitHub {
    owner = "atheme-legacy";
    repo = "libaosd";
    rev = finalAttrs.version;
    sha256 = "1cn7k0n74p6jp25kxwcyblhmbdvgw3mikvj0m2jh4c6xccfrgb9a";
  };

  nativeBuildInputs = [
    autoconf
    automake
    pkg-config
  ]
  ++ lib.optional stdenv.hostPlatform.isDarwin fixDarwinDylibNames;
  buildInputs = [
    cairo
    pango
    libx11
    libxcomposite
  ];
  enableParallelBuilding = true;

  preConfigure = ''
    ./autogen.sh
  '';

  postFixup = lib.optionalString stdenv.hostPlatform.isDarwin ''
    install_name_tool -change libaosd.dylib "$out/lib/libaosd.2.dylib" "$out/lib/libaosd-text.2.0.dylib"
    install_name_tool -change libaosd.dylib "$out/lib/libaosd.2.dylib" \
      -change libaosd-text.dylib "$out/lib/libaosd-text.2.dylib" "$out/bin/aosd_cat"
  '';

  meta = {
    longDescription = ''
      libaosd is an advanced on screen display library.

      It supports many modern features like anti-aliased text and
      composited rendering via XComposite, as well as support for
      rendering Cairo and Pango layouts.
    '';
    homepage = "https://github.com/atheme-legacy/libaosd";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ unode ];
    platforms = with lib.platforms; unix;
  };
})
