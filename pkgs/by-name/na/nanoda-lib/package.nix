{
  lib,
  rustPlatform,
  fetchFromGitHub,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "nanoda-lib";
  version = "0.4.33";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "ammkrn";
    repo = "nanoda_lib";
    rev = "a815a6a0e75c191c840b2c6fec03c7ec5f46da91";
    hash = "sha256-7h3Kvi8QdAZ5NLWjqGY7c0G30zUGERUV7IczyMYbQaU=";
  };

  cargoHash = "sha256-CMH2WOvzBCl3nNLiwlZoO5ISkhE0c7EXHYS+civFlo8=";

  meta = {
    description = "Library implementing type inference/checking functionality based on the Lean theorem prover";
    homepage = "https://github.com/ammkrn/nanoda_lib";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ drupol ];
    mainProgram = "nanoda_bin";
  };
})
