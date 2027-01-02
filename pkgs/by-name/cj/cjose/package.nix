{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  pkg-config,
  doxygen,
  check,
  jansson,
  openssl,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "cjose";
  version = "0.6.2.8";

  src = fetchFromGitHub {
    owner = "OpenIDC";
    repo = "cjose";
    rev = "v${finalAttrs.version}";
    sha256 = "sha256-6Z1mbjoKBmt2xfr6NHqHlaksZCLAELnMMNlrqZagR/c=";
  };

  nativeBuildInputs = [
    autoreconfHook
    pkg-config
    doxygen
  ];
  buildInputs = [
    jansson
    openssl
  ];
  nativeCheckInputs = [ check ];

  configureFlags = [
    "--with-jansson=${jansson}"
    "--with-openssl=${openssl.dev}"
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    homepage = "https://github.com/OpenIDC/cjose";
    changelog = "https://github.com/OpenIDC/cjose/blob/v${finalAttrs.version}/CHANGELOG.md";
    description = "C library for Javascript Object Signing and Encryption. This is a maintained fork of the original project";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ midchildan ];
    platforms = lib.platforms.all;
  };
})
