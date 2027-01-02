{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  libtool,
  fuse3,
  pkg-config,
  lz4,
  xz,
  zlib,
  lzo,
  zstd,
}:

stdenv.mkDerivation (finalAttrs: {

  pname = "squashfuse";
  version = "0.6.6";

  src = fetchFromGitHub {
    owner = "vasi";
    repo = "squashfuse";
    rev = finalAttrs.version;
    sha256 = "sha256-hy3F0yU7k7N46QQ+FkOXws2jHByp3rcBSvo3dSA8pv8=";
  };

  nativeBuildInputs = [
    autoreconfHook
    libtool
    pkg-config
  ];
  buildInputs = [
    lz4
    xz
    zlib
    lzo
    zstd
    fuse3
  ];

  meta = {
    description = "FUSE filesystem to mount squashfs archives";
    homepage = "https://github.com/vasi/squashfuse";
    maintainers = [ ];
    platforms = lib.platforms.unix;
    license = lib.licenses.bsd2;
  };
})
