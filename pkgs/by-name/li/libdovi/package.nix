{
  lib,
  rustPlatform,
  fetchCrate,
  cargo-c,
  buildPackages,
  stdenv,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "libdovi";
  version = "3.4.0";

  __structuredAttrs = true;

  src = fetchCrate {
    pname = "dolby_vision";
    inherit (finalAttrs) version;
    hash = "sha256-zYCBT10l4f4TCXzDbg8Uawx06/SylNxc89Yea2WmZuE=";
  };

  cargoHash = "sha256-UL3+cJqifltgO4es8VLal48E+e7xAlks15HNEhWWDI4=";

  nativeBuildInputs = [ cargo-c ];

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

  checkPhase = ''
    runHook preCheck
    ${buildPackages.rust.envVars.setEnv} cargo ctest -j $NIX_BUILD_CORES --release --frozen --prefix=${placeholder "out"} --target ${stdenv.hostPlatform.rust.rustcTarget}
    runHook postCheck
  '';

  meta = {
    description = "C library for Dolby Vision metadata parsing and writing";
    homepage = "https://crates.io/crates/dolby_vision";
    license = lib.licenses.mit;
    maintainers = [ ];
  };
})
