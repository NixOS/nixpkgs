{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
  cmake,
}:
mkLibretroCore {
  core = "mgba";
  version = "0-unstable-2026-12-08";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "mgba";
    rev = "0756cfb071bf1031b60777cfa02efa360a015c32";
    hash = "sha256-/yo07LKkWrsW5YkskjX+iJC2wuGaixYZ8MN1wuBVO44=";
  };

  # Use the deployment target of nixpkgs
  postPatch = ''
    substituteInPlace CMakeLists.txt \
      --replace-fail 'set(CMAKE_OSX_DEPLOYMENT_TARGET "10.6")' ""
  '';

  extraNativeBuildInputs = [ cmake ];
  cmakeFlags = [
    (lib.cmakeBool "LIBMGBA_ONLY" true)
    (lib.cmakeBool "BUILD_LIBRETRO" true)
  ];
  makefile = "Makefile";

  meta = {
    description = "Port of mGBA to libretro";
    homepage = "https://github.com/libretro/mgba";
    license = lib.licenses.mpl20;
  };
}
