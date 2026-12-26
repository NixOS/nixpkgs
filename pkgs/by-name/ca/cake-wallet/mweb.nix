{
  buildGoModule,
  lib,
  upstreamSrc,
  version,
}:

buildGoModule (finalAttrs: {
  pname = "cake-wallet-mweb";
  inherit version;
  src = upstreamSrc;

  sourceRoot = "${finalAttrs.src.name}/cw_mweb/go";

  # go mod vendor omits the C sources required by ltcmweb/secp256k1.
  proxyVendor = true;
  vendorHash = "sha256-LXuTA20Nk6rC0uFM/BD9qtobdPRhnOU1/HPA21zDyyQ=";

  buildPhase = ''
    runHook preBuild
    go build -p "$NIX_BUILD_CORES" -buildmode=c-shared -o libmweb.so .
    runHook postBuild
  '';

  # The Go module has no tests.
  doCheck = false;

  installPhase = ''
    runHook preInstall
    install -Dm755 libmweb.so "$out/lib/libmweb.so"
    install -Dm644 libmweb.h "$out/include/libmweb.h"
    runHook postInstall
  '';

  meta = {
    description = "Litecoin MWEB library used by Cake Wallet";
    homepage = "https://github.com/cake-tech/cake_wallet";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
  };
})
