{
  lib,
  stdenv,
  fetchurl,
  libgcrypt,
  libgpg-error,
  gettext,
}:

# library that allows libbluray to play BDplus protected bluray disks
# libaacs does not infringe DRM's right or copyright. See the legal page of the website for more info.

# Info on how to use / obtain aacs keys:
# http://vlc-bluray.whoknowsmy.name/
# https://wiki.archlinux.org/index.php/BluRay

stdenv.mkDerivation (finalAttrs: {
  pname = "libbdplus";
  version = "0.2.0";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchurl {
    url = "https://get.videolan.org/libbdplus/${finalAttrs.version}/libbdplus-${finalAttrs.version}.tar.bz2";
    sha256 = "sha256-uT7qPq7zPW6RVdLDSwaMUFSTqlpJNuYydPQ0KrD0Clg=";
  };

  buildInputs = [
    libgcrypt
    libgpg-error
  ];

  configureFlags = [
    "LIBGCRYPT_CONFIG=${lib.getExe' (lib.getDev libgcrypt) "libgcrypt-config"}"
    "GPG_ERROR_CONFIG=${lib.getExe' (lib.getDev libgpg-error) "gpg-error-config"}"
  ];

  meta = {
    homepage = "http://www.videolan.org/developers/libbdplus.html";
    description = "Library to access BD+ protected Blu-Ray disks";
    license = lib.licenses.lgpl21;
    maintainers = [ ];
    platforms = with lib.platforms; unix;
  };
})
