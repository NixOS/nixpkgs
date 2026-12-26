{
  lib,
  stdenv,
  fetchFromGitHub,
  rustPlatform,
  libiconv,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "fastmod";
  version = "0.4.4-unstable-2026-12-11";

  src = fetchFromGitHub {
    owner = "facebookincubator";
    repo = "fastmod";
    rev = "f38a9da7c4afac8b1835b03e1c4bde02e04b45f6";
    hash = "sha256-F+7GxEEb5583vZlzuQWRF8hfqDx9tzKwItDYFcLxPHU=";
  };

  cargoHash = "sha256-exvk7Xv12UwK02AojMBhse2DrurVtQ1b4zmxEJxGKrw=";

  buildInputs = lib.optionals stdenv.hostPlatform.isDarwin [
    libiconv
  ];

  meta = {
    description = "Utility that makes sweeping changes to large, shared code bases";
    mainProgram = "fastmod";
    homepage = "https://github.com/facebookincubator/fastmod";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ jduan ];
  };
})
