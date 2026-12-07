{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  pkg-config,
  libxml2,
  nettle_4,
  withGTK3 ? !stdenv.hostPlatform.isStatic,
  gtk3,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "stoken";
  version = "0.93";

  src = fetchFromGitHub {
    owner = "stoken-dev";
    repo = "stoken";
    rev = "v${finalAttrs.version}";
    hash = "sha256-8N7TXdBu37eXWIKCBdaXVW0pvN094oRWrdlcy9raddI=";
  };

  patches = [
    # https://github.com/stoken-dev/stoken/pull/83
    ./nettle-4-compat.patch
  ];

  strictDeps = true;

  nativeBuildInputs = [
    autoreconfHook
    pkg-config
  ];

  buildInputs = [
    libxml2
    nettle_4
  ]
  ++ lib.optionals withGTK3 [
    gtk3
  ];

  meta = {
    description = "Software Token for Linux/UNIX";
    homepage = "https://github.com/stoken-dev/stoken";
    license = lib.licenses.lgpl21Plus;
    maintainers = [ ];
    platforms = lib.platforms.all;
  };
})
