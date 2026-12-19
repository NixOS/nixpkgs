{
  lib,
  fetchFromGitHub,
  buildPythonPackage,
  rustPlatform,
  cargo,
  pkg-config,
  rustc,
  rustfmt,
  setuptools-rust,
  libsodium,
  openssl,
  msgpack,
  nixosTests,
}:

buildPythonPackage rec {
  pname = "etebase";
  version = "0.32.0";

  src = fetchFromGitHub {
    owner = "etesync";
    repo = "etebase-py";
    rev = "v${version}";
    hash = "sha256-fC/9SFWTtKz9ZxCIPNchriPGyTzTT+iyMPYQ2fmWsjk=";
  };

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit pname version src;
    hash = "sha256-zlfhTrAt3hZ5S3SJRZD1BgFAUDk0iXMLak78VPSoQks=";
  };

  pyproject = true;

  build-system = [ rustPlatform.maturinBuildHook ];

  nativeBuildInputs = [
    pkg-config
    rustfmt
    setuptools-rust
    rustPlatform.cargoSetupHook
    cargo
    rustc
  ];

  buildInputs = [
    libsodium
    openssl
  ];

  propagatedBuildInputs = [ msgpack ];

  postPatch = ''
    # Use system OpenSSL, which gets security updates.
    substituteInPlace Cargo.toml \
      --replace ', features = ["vendored"]' ""
  '';

  pythonImportsCheck = [ "etebase" ];

  passthru.tests = {
    inherit (nixosTests) etebase-server;
  };

  meta = {
    homepage = "https://www.etebase.com/";
    description = "Python client library for Etebase";
    license = lib.licenses.bsd3;
    maintainers = [ ];
  };
}
