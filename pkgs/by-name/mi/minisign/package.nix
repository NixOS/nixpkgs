{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  pkg-config,
  libsodium,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "minisign";
  version = "2.0.0";

  src = fetchFromGitHub {
    repo = "minisign";
    owner = "jedisct1";
    tag = finalAttrs.version;
    hash = "sha256-+prpTA2S62NZZiLhy2q48uV99Lr1i/Q1Gl0Yz+urwG0=";
  };

  nativeBuildInputs = [
    cmake
    pkg-config
  ];
  buildInputs = [ libsodium ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Simple tool for signing files and verifying signatures";
    longDescription = ''
      minisign uses public key cryptography to help facilitate secure (but not
      necessarily private) file transfer, e.g., of software artefacts. minisign
      is similar to and compatible with OpenBSD's signify.
    '';
    homepage = "https://jedisct1.github.io/minisign/";
    license = lib.licenses.isc;
    maintainers = with lib.maintainers; [ sotormd ];
    platforms = lib.platforms.unix;
    mainProgram = "minisign";
  };
})
