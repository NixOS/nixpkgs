{
  lib,
  stdenv,
  fetchurl,
  bashNonInteractive,
  pkg-config,
  fuse3,
  xz,
  zlib,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "avfs";
  version = "1.3.0";
  src = fetchurl {
    url = "mirror://sourceforge/avf/${finalAttrs.version}/avfs-${finalAttrs.version}.tar.bz2";
    sha256 = "sha256-B81p1MDH7QgOgP8EDZgChkBa04pEP9xS3Dle/vEcRLE=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [
    bashNonInteractive # Shebangs of davpass, ftppass, mountavfs, umountavfs and the extfs scripts
    fuse3
    xz
    zlib
  ];

  env = lib.optionalAttrs stdenv.cc.isClang {
    NIX_CFLAGS_COMPILE = "-Wno-error=incompatible-function-pointer-types";
  };

  configureFlags = [
    "--enable-library"
    "--enable-fuse"
  ]
  ++ lib.optional stdenv.hostPlatform.isDarwin "--with-system-zlib";

  # avfs-config runs on the build platform, so patch it before the fixup
  # phase patches the other scripts for the host.
  postInstall = ''
    patchShebangs --build $out/bin/avfs-config
  '';

  meta = {
    homepage = "https://avf.sourceforge.net/";
    description = "Virtual filesystem that allows browsing of compressed files";
    platforms = lib.platforms.unix;
    license = lib.licenses.gpl2Only;
    maintainers = with lib.maintainers; [ tbutter ];
  };
})
