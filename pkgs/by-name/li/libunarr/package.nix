{
  lib,
  stdenv,
  fetchurl,
  cmake,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libunarr";
  version = "1.2.1";

  src = fetchurl {
    url = "https://github.com/selmf/unarr/releases/download/v${finalAttrs.version}/unarr-${finalAttrs.version}.tar.xz";
    hash = "sha256-zgD+5N0cjDQpw+l8LydLppNBB3xnQ2hxT9XYH4S647Q=";
  };

  postPatch = ''
    substituteInPlace CMakeLists.txt \
      --replace-fail "AppleClang" "Clang"
  '';

  nativeBuildInputs = [
    cmake
  ];

  meta = {
    homepage = "https://github.com/selmf/unarr";
    description = "Lightweight decompression library with support for rar, tar and zip archives";
    license = lib.licenses.lgpl3Plus;
    maintainers = with lib.maintainers; [ wegank ];
    platforms = lib.platforms.unix;
  };
})
