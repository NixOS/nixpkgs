{
  lib,
  rustPlatform,
  fetchCrate,
  pkg-config,
  udev,
  avrdude,
  makeBinaryWrapper,
  nix-update-script,
  testers,
  ravedude,
  stdenv,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "ravedude";
  version = "0.3.0";

  src = fetchCrate {
    inherit (finalAttrs) pname version;
    hash = "sha256-GIcZaGQHvI1/l2w3Utvc7jNGUTnDfOwpN5XHq7RyDHw=";
  };

  cargoHash = "sha256-Md4RCi2MMIiCFYhr5WmIUPG7i4EIUbYzHtPtyASe2Bw=";

  nativeBuildInputs = [
    pkg-config
    makeBinaryWrapper
  ];

  buildInputs = lib.optionals stdenv.hostPlatform.isLinux [ udev ];

  postInstall = ''
    wrapProgram $out/bin/ravedude --suffix PATH : ${lib.makeBinPath [ avrdude ]}
  '';

  passthru = {
    updateScript = nix-update-script { };
    tests.version = testers.testVersion {
      package = ravedude;
      version = "v${finalAttrs.version}";
    };
  };

  meta = {
    description = "Tool to easily flash code onto an AVR microcontroller with avrdude";
    homepage = "https://crates.io/crates/ravedude";
    license =
      with lib.licenses;
      OR [
        mit
        asl20
      ];
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
    maintainers = with lib.maintainers; [
      rvarago
      liff
    ];
    mainProgram = "ravedude";
  };
})
