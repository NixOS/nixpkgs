{
  stdenv,
  lib,
  fetchFromGitHub,
  cmake,
  pkg-config,
  libgcrypt,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "libcotp";
  version = "4.3.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "paolostivanin";
    repo = "libcotp";
    tag = "v${finalAttrs.version}";
    hash = "sha256-wmb50FmX8OVAzjpOl3AiH+9ZMXiITJB3XgZ/g/z2a9Q=";
  };

  buildInputs = [ libgcrypt ];

  nativeBuildInputs = [
    cmake
    pkg-config
  ];

  meta = {
    description = "C library that generates TOTP and HOTP";
    homepage = "https://github.com/paolostivanin/libcotp";
    changelog = "https://github.com/paolostivanin/libcotp/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ alexbakker ];
    platforms = lib.platforms.all;
  };
})
