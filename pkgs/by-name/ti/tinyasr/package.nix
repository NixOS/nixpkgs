{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  fixDarwinDylibNames,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "tinyasr";
  version = "0-unstable-2026-11-25";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "dkaraush";
    repo = "tinyasr";
    rev = "e034289132667fa8e87dd8d474a4dc59d447b2dc";
    hash = "sha256-7dLdnG+XDUqfY5zned139Jk80sMcl0VduXx1MCyRYwc=";
  };

  # package has no dependencies
  cargoVendorDir = "vendor";

  postPatch = ''
    substituteInPlace ./Cargo.toml \
      --replace-fail 'crate-type = ["rlib", "staticlib"]' \
                     'crate-type = ["cdylib"]'
  '';

  postInstall = ''
    install -Dm644 include/tinyasr.h -t "$out/include/tinyasr"
  '';

  nativeBuildInputs = lib.optionals stdenv.hostPlatform.isDarwin [
    fixDarwinDylibNames
  ];

  buildFeatures = [ "c-api" ];

  meta = {
    description = "Tiny Automatic Speech Recognition library";
    homepage = "https://github.com/dkaraush/tinyasr";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ nickcao ];
  };
})
