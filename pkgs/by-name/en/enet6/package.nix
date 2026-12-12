{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "enet6";
  version = "6.1.4";

  src = fetchFromGitHub {
    owner = "SirLynix";
    repo = "enet6";
    tag = "v${finalAttrs.version}";
    hash = "sha256-TRoHn4oVuVuXIAwYZ6IR67hEItFqYFQsWEC0nW1aTX0=";
  };

  nativeBuildInputs = [
    cmake
  ];

  meta = {
    homepage = "https://github.com/SirLynix/enet6";
    description = "A fork of ENet (reliable UDP networking library) in order to add IPv6 support";
    license = lib.licenses.mit;
    maintainers = [ ];
    platforms = lib.platforms.unix;
  };
})
