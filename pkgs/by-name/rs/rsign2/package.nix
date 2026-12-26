{
  lib,
  rustPlatform,
  fetchCrate,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "rsign2";
  version = "0.7.0";

  src = fetchCrate {
    inherit (finalAttrs) pname version;
    hash = "sha256-V7pe4LaitTfQhdBW7OZxK3IRtsc/H2q4DR3yhQLKd+0=";
  };

  cargoHash = "sha256-CYbWYjzdg87IoaH1HSC7xMgT6UkREa4jdfDzht7KG+k=";

  meta = {
    description = "Command-line tool to sign files and verify signatures";
    homepage = "https://github.com/jedisct1/rsign2";
    license = lib.licenses.mit;
    maintainers = [ ];
    mainProgram = "rsign";
  };
})
