{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "clipper2";
  version = "3.0.0";

  src = fetchFromGitHub {
    owner = "PolyClipping";
    repo = "Clipper2";
    tag = "Clipper2_${finalAttrs.version}";
    hash = "sha256-B1iGhYSrgJ2NdO1iz8ly3s1iigHiF3ih2k4al1mrXJs=";
  };

  sourceRoot = "${finalAttrs.src.name}/CPP";

  nativeBuildInputs = [
    cmake
  ];

  cmakeFlags = [
    "-DCLIPPER2_EXAMPLES=OFF"
    "-DCLIPPER2_TESTS=OFF"
    "-DBUILD_SHARED_LIBS=ON"
  ];

  env.NIX_CFLAGS_COMPILE = lib.optionalString stdenv.cc.isClang "-Wno-error=implicit-const-int-float-conversion";

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Polygon Clipping and Offsetting - C++ Only";
    longDescription = ''
      The Clipper2 library performs intersection, union, difference and XOR boolean operations on both simple and
      complex polygons. It also performs polygon offsetting.
    '';
    homepage = "https://github.com/PolyClipping/Clipper2";
    license = lib.licenses.boost;
    maintainers = [ lib.maintainers.cadkin ];
    platforms = lib.platforms.all;
  };
})
