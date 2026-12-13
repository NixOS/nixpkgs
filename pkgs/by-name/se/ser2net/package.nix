{
  autoreconfHook,
  fetchFromGitHub,
  gensio,
  lib,
  libyaml,
  libxcrypt,
  meson,
  ninja,
  nix-update-script,
  pam,
  pkg-config,
  stdenv,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "ser2net";
  version = "4.6.11";

  src = fetchFromGitHub {
    owner = "cminyard";
    repo = "ser2net";
    rev = "v${finalAttrs.version}";
    hash = "sha256-q7uhQbmirsB5JyvxZTG3QG1J9zypNwCH+RRtrGD9M3o=";
  };

  passthru = {
    updateScript = nix-update-script { };
  };

  nativeBuildInputs = [
    pkg-config
    meson
    ninja
  ];

  buildInputs = [
    gensio
    libyaml
    libxcrypt
    pam
  ];

  mesonFlags = [
    "--buildtype=release"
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
