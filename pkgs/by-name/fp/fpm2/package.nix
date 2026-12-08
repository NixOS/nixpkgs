{
  lib,
  stdenv,
  fetchurl,
  fetchpatch,
  pkg-config,
  gnupg,
  gtk3,
  libxml2,
  nettle_4,
  meson,
  ninja,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "fpm2";
  version = "0.90.2";

  src = fetchurl {
    url = "https://als.regnet.cz/fpm2/download/fpm2-${finalAttrs.version}.tar.xz";
    hash = "sha256-hbKplr2/ZQKLkqjB187tYnh1YFYjRKP2Y5fnzYXXIDA=";
  };

  patches = [
    (fetchpatch {
      url = "https://aur.archlinux.org/cgit/aur.git/plain/fix-nettle-digest.patch?h=fpm2&id=ab5fb15bbfa561771e3e691ad6160796c3f629c9";
      hash = "sha256-WcR7c8SvzD92KRPcrJDlaVR672P4AFfrtc6Lg3i4z+U=";
    })
  ];

  nativeBuildInputs = [
    meson
    pkg-config
    ninja
  ];
  buildInputs = [
    gnupg
    gtk3
    libxml2
    nettle_4
  ];

  meta = {
    description = "GTK2 port from Figaro's Password Manager originally developed by John Conneely, with some new enhancements";
    mainProgram = "fpm2";
    homepage = "https://als.regnet.cz/fpm2/";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [ hce ];
  };
})
