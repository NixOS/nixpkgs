{
  lib,
  stdenv,
  fetchurl,
  xorgproto,
  libxt,
  libx11,
  gifview ? false,
  static ? stdenv.hostPlatform.isStatic,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "gifsicle";
  version = "1.100";

  src = fetchurl {
    url = "https://www.lcdf.org/gifsicle/gifsicle-${finalAttrs.version}.tar.gz";
    hash = "sha256-q8We5zjIwJ2XpbXkc9AMtDMW2+SvlBxMKEDjLKAd84Y=";
  };

  buildInputs = lib.optionals gifview [
    xorgproto
    libxt
    libx11
  ];

  configureFlags = lib.optional (!gifview) "--disable-gifview";

  env.LDFLAGS = lib.optionalString static "-static";

  doCheck = true;
  checkPhase = ''
    ./src/gifsicle --info logo.gif
  '';

  meta = {
    description = "Command-line tool for creating, editing, and getting information about GIF images and animations";
    homepage = "https://www.lcdf.org/gifsicle/";
    license = lib.licenses.gpl2Only;
    platforms = lib.platforms.all;
    maintainers = with lib.maintainers; [ zimbatm ];
  };
})
