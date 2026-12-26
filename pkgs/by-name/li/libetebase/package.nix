{
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  libsodium,
  openssl,
  lib,
  stdenv,
  testers,
  libetebase,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "libetebase";
  version = "0.6.0";

  src = fetchFromGitHub {
    owner = "etesync";
    repo = "libetebase";
    tag = "v${finalAttrs.version}";
    hash = "sha256-FZAl6+lbKRHotyNuswR1V52HnW9mICn4IGDShAaIbQc=";
  };

  cargoHash = "sha256-hSD9e979p4CPDLSsYe2rL8zm7fD+JEBn+WmNa86pDLA=";

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [
    libsodium
    openssl
  ];

  postInstall = ''
    install -d $out/lib/pkgconfig
    sed s#@prefix@#$out#g etebase.pc.in > $out/lib/pkgconfig/etebase.pc
    install -Dm644 EtebaseConfig.cmake -t $out/lib/cmake/Etebase
    install -Dm644 target/etebase.h -t $out/include/etebase
    ln -s $out/lib/libetebase.so $out/lib/libetebase.so.0
  '';

  passthru.tests.pkg-config = testers.testMetaPkgConfig libetebase;

  meta = {
    description = "C library for Etebase";
    homepage = "https://www.etebase.com/";
    license = lib.licenses.bsd3;
    broken = stdenv.hostPlatform.isDarwin;
    maintainers = with lib.maintainers; [ laalsaas ];
    pkgConfigModules = [ "etebase" ];
  };
})
