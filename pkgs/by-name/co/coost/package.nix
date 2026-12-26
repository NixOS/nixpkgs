{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  curl,
  openssl,
  gitUpdater,
  withCurl ? true,
  withOpenSSL ? true,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "coost";
  version = "4.0.1";

  src = fetchFromGitHub {
    owner = "idealvin";
    repo = "coost";
    tag = "v${finalAttrs.version}";
    hash = "sha256-1L0K7ut/tZtGY0yKIoeaWnSe556XacjTvECaUfxS/i0=";
  };

  nativeBuildInputs = [ cmake ];
  buildInputs = lib.optional withCurl curl ++ lib.optional withOpenSSL openssl;

  cmakeFlags = [
    # static is recommanded by upstream
    (lib.cmakeBool "BUILD_SHARED_LIBS" false)
    (lib.cmakeBool "FPIC" true)
  ];

  outputs = [
    "out"
    "dev"
  ];

  passthru.updateScript = gitUpdater {
    rev-prefix = "v";
    allowedVersions = "^[0-9]";
  };

  meta = {
    description = "Tiny boost library in C++11";
    homepage = "https://github.com/idealvin/coost";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.sigmanificient ];
    platforms = lib.platforms.unix;
  };
})
