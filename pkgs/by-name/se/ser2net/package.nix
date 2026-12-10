{
  autoreconfHook,
  fetchFromGitHub,
  gensio,
  lib,
  libyaml,
  libxcrypt,
  nix-update-script,
  pkg-config,
  stdenv,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "ser2net";
  version = "4.6.10";

  src = fetchFromGitHub {
    owner = "cminyard";
    repo = "ser2net";
    rev = "v${finalAttrs.version}";
    hash = "sha256-cUbrb2x2qg3n8sLiZziaFlvHe02q7OIiAUOz7WWcK90=";
  };

  passthru = {
    updateScript = nix-update-script { };
  };

  nativeBuildInputs = [
    pkg-config
    autoreconfHook
  ];

  buildInputs = [
    gensio
    libyaml
    libxcrypt
  ];

  meta = {
    description = "Serial to network connection server";
    homepage = "https://github.com/cminyard/ser2net";
    license = lib.licenses.gpl2Only;
    maintainers = with lib.maintainers; [ emantor ];
    platforms = with lib.platforms; linux;
    mainProgram = "ser2net";
  };
})
