{
  stdenv,
  fetchFromGitHub,
  lib,
  openssl,
  nix-update-script,
  rustPlatform,
  pkg-config,
}:

rustPlatform.buildRustPackage rec {
  pname = "rpm-sequoia";
  version = "1.10.3";

  src = fetchFromGitHub {
    owner = "rpm-software-management";
    repo = "rpm-sequoia";
    tag = "v${version}";
    hash = "sha256-16nCWSAubI65+sNiiujmnlpbXAta5ONDPU7c1YFUT9Y=";
  };

  cargoHash = "sha256-sR5wytrF8B3Tjm7uYXpI4ZLH2nBttgf/5S0KoSP1dLU=";

  patches = [
    ./objdump.patch
  ];

  nativeBuildInputs = [
    pkg-config
    rustPlatform.bindgenHook
  ];

  buildInputs = [ openssl ];

  buildNoDefaultFeatures = true; # default features builds nettle-sys
  buildFeatures = [
    "crypto-openssl"
  ];

  # Tests will parse the symbols, on darwin we have two issues:
  # - library name is hardcoded to librpm_sequoia.so
  # - The output of the objdump differs and the parsing logic needs to be adapted
  doCheck = !stdenv.hostPlatform.isDarwin;

  outputs = [
    "out"
    "dev"
  ];

  env = {
    # Ensure the generated .pc file gets the correct prefix
    PREFIX = placeholder "out";
    # https://github.com/rpm-software-management/rpm-sequoia/blob/8e0b76e1e75c83d7d8e6f38976b0c83b52ebe7ee/tests/symbols.rs#L12-L15
    # unit tests by default re-invoke `cargo build`, which ignores nixpkgs custom build flags (such as using openssl instead of nettle backend)
    TEST_DONT_BUILD_LIB = true;
  };

  # Install extra files, the same as this is done on fedora:
  # https://src.fedoraproject.org/rpms/rust-rpm-sequoia/blob/f41/f/rust-rpm-sequoia.spec#_81
  preInstall =
    # Install the generated pc file for consumption by the dependents
    ''
      install -Dm644 target/release/rpm-sequoia.pc -t $dev/lib/pkgconfig
    ''
    +
      # Dependents will rely on the versioned symlinks
      lib.optionalString (!stdenv.hostPlatform.isDarwin) ''
        install -d $out/lib
        find target/release/ \
          -maxdepth 1 \
          -type l -name 'librpm_sequoia.*' \
          -exec cp --no-dereference {} $out/lib/ \;
      ''
    + lib.optionalString stdenv.hostPlatform.isDarwin ''
      install -d $out/lib
      ln -s librpm_sequoia.dylib $out/lib/librpm_sequoia.${version}.dylib
    '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "OpenPGP backend for rpm using Sequoia PGP";
    homepage = "https://sequoia-pgp.org/";
    license = lib.licenses.gpl2Plus;
    maintainers = with lib.maintainers; [ baloo ];
  };
}
