{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  openal,
  libvorbis,
  opusfile,
  libsndfile,
}:

stdenv.mkDerivation {
  pname = "alure2";
  version = "0-unstable-2026-06-15";

  src = fetchFromGitHub {
    owner = "kcat";
    repo = "alure";
    rev = "60d44d7a8322df2e6b9c8f58cdd59bb197ebb698";
    hash = "sha256-b/+3oRkD0CrzG0PQmO/JtLIb5OdZY1wuFTJTlF3ZZEA=";
  };

  nativeBuildInputs = [ cmake ];
  buildInputs = [
    openal
    libvorbis
    opusfile
    libsndfile
  ];

  meta = {
    description = "Utility library for OpenAL, providing a C++ API and managing common tasks that include file loading, caching, and streaming";
    homepage = "https://github.com/kcat/alure";
    license = lib.licenses.zlib;
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [ McSinyx ];
  };
}
