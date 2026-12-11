{
  lib,
  stdenv,
  rustPlatform,
  fetchCrate,
  fixDarwinDylibNames,
  haskellPackages,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "rure";
  version = "0.2.5";

  src = fetchCrate {
    inherit (finalAttrs) pname version;
    hash = "sha256-yff0u6kbLNgNLy0SFlvI6+q5J3N0NKjlYmIM2sus17o=";
  };

  cargoHash = "sha256-EAy4ayXFfLruMihwb32tReHCVlEhz9eykVb3nbKhSAo=";

  outputs = [
    "out"
    "dev"
  ];

  # Headers are not handled by cargo nor buildRustPackage
  postInstall = ''
    install -Dm644 include/rure.h -t "$dev/include"
  '';

  nativeBuildInputs = lib.optionals stdenv.hostPlatform.isDarwin [
    fixDarwinDylibNames
  ];

  passthru = {
    updateScript = nix-update-script { };
    tests.haskell-bindings = haskellPackages.regex-rure;
  };

  meta = {
    description = "C API for Rust's regular expression library";
    homepage = "https://crates.io/crates/rure";
    license = [
      lib.licenses.mit
      lib.licenses.asl20
    ];
    maintainers = [ lib.maintainers.sternenseemann ];
  };
})
