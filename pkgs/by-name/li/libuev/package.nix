{
  lib,
  stdenv,
  fetchFromGitHub,
  pkg-config,
  autoreconfHook,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libuev";
  version = "3.0.0";

  src = fetchFromGitHub {
    owner = "troglobit";
    repo = "libuev";
    rev = "v${finalAttrs.version}";
    hash = "sha256-RvDkZkXBDbkTkb4hZDjMylLsa7hoMxp7kzMnKoR5szk=";
  };

  nativeBuildInputs = [
    pkg-config
    autoreconfHook
  ];

  meta = {
    description = "Lightweight event loop library for Linux epoll() family APIs";
    homepage = "https://codedocs.xyz/troglobit/libuev/";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [ vifino ];
  };
})
