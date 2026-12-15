{
  lib,
  rustPlatform,
  fetchFromGitHub,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "cargo-readme";
  version = "3.4.2";

  src = fetchFromGitHub {
    owner = "webern";
    repo = "cargo-readme";
    rev = "v${finalAttrs.version}";
    sha256 = "sha256-7VZtgTVm/u3M92GmS9L8U7E/zBFriYgC+Tra9uDgvOg=";
  };

  cargoHash = "sha256-FUIeVvGfzvaqu3LAzAatmXvcC2HTBX8YpUG5Yc/l244=";

  # disable doc tests
  cargoTestFlags = [
    "--bins"
    "--lib"
  ];

  meta = {
    description = "Generate README.md from docstrings";
    mainProgram = "cargo-readme";
    homepage = "https://github.com/livioribeiro/cargo-readme";
    license = with lib.licenses; [
      mit
      asl20
    ];
    maintainers = with lib.maintainers; [
      matthiasbeyer
      sshine
    ];
  };
})
