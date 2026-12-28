{
  lib,
  stdenv,
  fetchFromGitHub,
  pkg-config,
  autoreconfHook,
  c-ares,
  openssl,
  unstableGitUpdater,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "sipsak";
  version = "0.9.7-unstable-2026-12-22";

  src = fetchFromGitHub {
    owner = "nils-ohlmeier";
    repo = "sipsak";
    rev = "b11fc121a2e61a4c717edc39439f9137ee792574";
    hash = "sha256-47LSxWxSOse5qweX8zW95oqAEhQ98Rx0T6NiOFgEKfw=";
  };

  nativeBuildInputs = [
    pkg-config
    autoreconfHook
  ];

  buildInputs = [
    openssl
    c-ares
  ];

  env.NIX_CFLAGS_COMPILE = "-std=gnu89";

  passthru = {
    updateScript = unstableGitUpdater { };
  };

  meta = {
    homepage = "https://github.com/nils-ohlmeier/sipsak";
    description = "SIP Swiss army knife";
    license = lib.licenses.gpl2Plus;
    maintainers = [ ];
    platforms = with lib.platforms; unix;
    mainProgram = "sipsak";
  };
})
