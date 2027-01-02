{
  lib,
  rustPlatform,
  fetchFromGitHub,
}:

rustPlatform.buildRustPackage {
  pname = "con-ron";
  version = "0-unstable-2026-12-15";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "leanprover";
    repo = "con-ron";
    rev = "f902c7760ff8f4a63d711d8427ba6b10401630da";
    hash = "sha256-QOdV6yPOBnWlqdCZON4q8vnpUoyQP6k/9IOU42aLHFg=";
  };

  cargoHash = "sha256-cxUCIOZDmZ1F2YoNQ2+C5XRUxPowGHZdVJ7ZPhnOjUc=";

  meta = {
    description = "Rust port of con-leche";
    license = lib.licenses.asl20;
    homepage = "https://github.com/leanprover/con-ron";
    maintainers = with lib.maintainers; [
      alejo7797
      stephen-huan
    ];
  };
}
