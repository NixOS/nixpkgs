{
  lib,
  fetchFromGitHub,
  rustPlatform,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "ifrextractor-rs";
  version = "1.7.0";

  src = fetchFromGitHub {
    owner = "LongSoft";
    repo = "ifrextractor-rs";
    rev = "v${finalAttrs.version}";
    hash = "sha256-n8IJeiWF8eWgi95Sa9una5uXMBs6ztyKufVMy5i81uw=";
  };

  cargoHash = "sha256-yKI45OMD5fSnzWgUyY9v2H2Yp6mOCV7HWWYFA+qX/QI=";

  meta = {
    description = "Rust utility to extract UEFI IFR data into human-readable text";
    mainProgram = "ifrextractor";
    homepage = "https://github.com/LongSoft/IFRExtractor-RS";
    license = lib.licenses.bsd2;
    maintainers = with lib.maintainers; [ jiegec ];
  };
})
