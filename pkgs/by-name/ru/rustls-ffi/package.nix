{
  lib,
  stdenv,
  fetchFromGitHub,
  rustPlatform,
  cargo-c,
  validatePkgConfig,
  buildPackages,
  aws-lc,
  cacert,
  libiconv,
  curl,
  testers,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "rustls-ffi";
  version = "0.15.8";

  src = fetchFromGitHub {
    owner = "rustls";
    repo = "rustls-ffi";
    tag = "v${finalAttrs.version}";
    hash = "sha256-oAROy4ntKN21FRHySOyxrBdkHeaD0EcL6gfe+DoUUuM=";
  };

  cargoHash = "sha256-XOHePa8HACYOe81flIaW8ctAsjWwkYqOuzpKfGPjspI=";

  buildInputs = [
    aws-lc
  ];

  propagatedBuildInputs = lib.optionals stdenv.hostPlatform.isDarwin [
    libiconv
  ];

  nativeBuildInputs = [
    cargo-c
    validatePkgConfig
  ];

  nativeCheckInputs = [ cacert ];

  buildPhase = ''
    runHook preBuild
    ${buildPackages.rust.envVars.setEnv} cargo cbuild -j $NIX_BUILD_CORES --release --frozen --prefix=${placeholder "out"} --target ${stdenv.hostPlatform.rust.rustcTarget}
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    ${buildPackages.rust.envVars.setEnv} cargo cinstall -j $NIX_BUILD_CORES --release --frozen --prefix=${placeholder "out"} --target ${stdenv.hostPlatform.rust.rustcTarget}
    runHook postInstall
  '';

  passthru.tests = {
    curl = curl.override {
      opensslSupport = false;
      rustlsSupport = true;
      http3Support = false; # rustls-ffi doesn't yet support QUIC
      rustls-ffi = finalAttrs.finalPackage;
    };
    pkg-config = testers.testMetaPkgConfig finalAttrs.finalPackage;
  };

  meta = {
    description = "C-to-rustls bindings";
    homepage = "https://github.com/rustls/rustls-ffi/";
    pkgConfigModules = [ "rustls" ];
    license = with lib.licenses; [
      mit
      asl20
      isc
    ];
    maintainers = [
      lib.maintainers.lesuisse
      lib.maintainers.cpu
    ];
  };
})
