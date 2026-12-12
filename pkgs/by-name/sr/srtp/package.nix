{
  lib,
  stdenv,
  fetchFromGitHub,
  libpcap,
  meson,
  ninja,
  openssl,
  pkg-config,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libsrtp";
  version = "2.8.1";

  src = fetchFromGitHub {
    owner = "cisco";
    repo = "libsrtp";
    tag = "v${finalAttrs.version}";
    hash = "sha256-kLuz3gPVDhm1fzcrXL4xky+hrTprJbcxgQCyb4nVThQ=";
  };

  outputs = [
    "out"
    "dev"
  ];

  nativeBuildInputs = [
    meson
    ninja
    pkg-config
  ];

  buildInputs = [
    libpcap
    openssl
  ];

  strictDeps = true;

  # rtpw tests hang
  preConfigure = ''
    rm test/rtpw_test.sh \
       test/rtpw_test_gcm.sh
  '';

  mesonFlags = [
    (lib.mesonOption "crypto-library" "openssl")
    (lib.mesonEnable "crypto-library-kdf" false)
    (lib.mesonEnable "doc" false)
    (lib.mesonEnable "tests" finalAttrs.finalPackage.doCheck)
  ];

  doCheck = true;

  passthru.tests.pkg-config = testers.hasPkgConfigModules {
    package = finalAttrs.finalPackage;
  };

  __structuredAttrs = true;

  meta = {
    homepage = "https://github.com/cisco/libsrtp";
    description = "Secure RTP (SRTP) Reference Implementation";
    license = lib.licenses.bsd3;
    platforms = lib.platforms.all;
    maintainers = with lib.maintainers; [ r-burns ];
    pkgConfigModules = [ "libsrtp2" ];
  };
})
