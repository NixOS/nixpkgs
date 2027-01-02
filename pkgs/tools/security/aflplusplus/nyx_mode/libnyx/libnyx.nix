{
  lib,
  stdenv,
  rustPlatform,
  aflplusplus,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "aflplusplus-libnyx";
  inherit (aflplusplus) version src;

  sourceRoot = "${finalAttrs.src.name}/nyx_mode/libnyx/libnyx";

  cargoLock.lockFile = ./Cargo.lock;

  postPatch = ''
    cp ${finalAttrs.cargoDeps.lockFile} Cargo.lock
  '';

  doCheck = false;

  installPhase = ''
    runHook preInstall
    mkdir -p $out/lib
    cp "target/${stdenv.hostPlatform.rust.rustcTarget}/release/liblibnyx.so" $out/lib/libnyx.so
    runHook postInstall
  '';

  meta = {
    homepage = "https://github.com/nyx-fuzz/libnyx";
    description = "Rust library to build hypervisor-based snapshot fuzzers";
    license = lib.licenses.gpl2Only;
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [ ekzyis ];
  };
})
