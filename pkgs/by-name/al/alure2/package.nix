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

  # libc++ only has the std::future_error constructor used here since C++17
  postPatch = ''
    substituteInPlace CMakeLists.txt \
      --replace-fail "set(CMAKE_CXX_STANDARD 14)" "set(CMAKE_CXX_STANDARD 17)"
  '';

  # Use openal-soft instead of the deprecated OpenAL framework
  cmakeFlags = lib.optionals stdenv.hostPlatform.isDarwin [
    (lib.cmakeFeature "OPENAL_INCLUDE_DIR" "${openal}/include/AL")
    (lib.cmakeFeature "OPENAL_LIBRARY" "${openal}/lib/libopenal.dylib")
  ];

  meta = {
    description = "Utility library for OpenAL, providing a C++ API and managing common tasks that include file loading, caching, and streaming";
    homepage = "https://github.com/kcat/alure";
    license = lib.licenses.zlib;
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
    maintainers = with lib.maintainers; [ McSinyx ];
  };
}
