{
  lib,
  fetchCrate,
  nftables,
  rustPlatform,
  pkg-config,
  aws-lc,
  zstd,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "vopono";
  version = "1.0.2";

  src = fetchCrate {
    inherit (finalAttrs) pname version;
    hash = "sha256-/zy5VKZO0dptLqM+4kVD3U9p/udgrxw/myjMSBYyDQU=";
  };

  cargoHash = "sha256-KZEPvIO64pIqq9fDG+2IJSLyrF8RNgFmVrQM2dGSwno=";

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [
    aws-lc
    zstd
  ];

  nativeCheckInputs = [ nftables ];

  meta = {
    description = "Run applications through VPN connections in network namespaces";
    homepage = "https://github.com/jamesmcm/vopono";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.linux;
    maintainers = [ lib.maintainers.romildo ];
    mainProgram = "vopono";
  };
})
