{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  fixDarwinDylibNames,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "tinyasr";
  version = "0-unstable-2026-12-10";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "dkaraush";
    repo = "tinyasr";
    rev = "bd8e59900de75a18ce1dc0041d6afb703a53c117";
    hash = "sha256-LvX03ssQWJW4chY10gZCXBX+9XTiqAW1NRaUNPkc16M=";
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
