{
  lib,
  rustPlatform,
  fetchCrate,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "faketty";
  version = "1.0.22";

  __structuredAttrs = true;

  src = fetchCrate {
    inherit (finalAttrs) pname version;
    hash = "sha256-TXweBRvdMaZBC+e1J1vi6//jYDKWI1sC7z3wa7qsXyQ=";
  };

  cargoHash = "sha256-d/T7ss9Heyb7TK9GmJvFWrmnmyFQYCG9JkrldC9LX9I=";

  postPatch = ''
    patchShebangs tests/test.sh
  '';

  meta = {
    description = "Wrapper to execute a command in a pty, even if redirecting the output";
    homepage = "https://github.com/dtolnay/faketty";
    changelog = "https://github.com/dtolnay/faketty/releases/tag/${finalAttrs.version}";
    license =
      with lib.licenses;
      OR [
        asl20
        mit
      ];
    maintainers = with lib.maintainers; [ figsoda ];
    mainProgram = "faketty";
  };
})
