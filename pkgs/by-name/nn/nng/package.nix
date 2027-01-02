{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  ninja,
  openssl_4_1,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "nng";
  version = "1.12.4";

  src = fetchFromGitHub {
    owner = "nanomsg";
    repo = "nng";
    rev = "v${finalAttrs.version}";
    hash = "sha256-mAYqCullaqNh82Lvg603gHzvhPnhhLFC5fDu6Qt1Hz0=";
  };

  nativeBuildInputs = [
    cmake
    ninja
    openssl_4_1
  ];

  buildInputs = [ openssl_4_1 ];

  cmakeFlags = [
    "-G Ninja"
    (lib.cmakeBool "BUILD_SHARED_LIBS" (!stdenv.hostPlatform.isStatic))
    "-DNNG_ENABLE_TLS=ON"
    "-DNNG_TLS_ENGINE=openssl"
  ];

  meta = {
    homepage = "https://nng.nanomsg.org/";
    description = "Nanomsg next generation";
    license = lib.licenses.mit;
    mainProgram = "nngcat";
    platforms = lib.platforms.unix;
    maintainers = with lib.maintainers; [ nviets ];
  };
})
