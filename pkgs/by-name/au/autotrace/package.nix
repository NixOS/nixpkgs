{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchpatch,
  autoreconfHook,
  gettext,
  intltool,
  pkg-config,
  glib,
  imagemagick,
  libpng,
  pstoedit,
  versionCheckHook,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "autotrace";
  version = "0.31.14";

  src = fetchFromGitHub {
    owner = "autotrace";
    repo = "autotrace";
    tag = finalAttrs.version;
    hash = "sha256-0+4T/rZ619rkgZszYDTAsqy0GIQJGCNzsYckQ5+VG5w=";
  };

  nativeBuildInputs = [
    autoreconfHook
    gettext
    intltool
    pkg-config
  ];

  buildInputs = [
    glib
    imagemagick
    libpng
    pstoedit
  ];

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  meta = {
    homepage = "https://github.com/autotrace/autotrace";
    changelog = "https://github.com/autotrace/autotrace/blob/${finalAttrs.src.tag}/NEWS";
    description = "Utility for converting bitmap into vector graphics";
    platforms = lib.platforms.unix;
    maintainers = with lib.maintainers; [ kamadorueda ];
    license = lib.licenses.gpl2;
    mainProgram = "autotrace";
  };
})
