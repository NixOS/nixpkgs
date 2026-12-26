{
  lib,
  rustPlatform,
  fetchCrate,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "runiq";
  version = "2.1.0";

  src = fetchCrate {
    inherit (finalAttrs) pname version;
    hash = "sha256-mTGgByXMLBmdcGG2mdofwG9sgJv8o+UwwvU19OI0U/4=";
  };

  cargoHash = "sha256-SzSAwa8Mah1fLqoyu+NRQ77IJvbX3VhAqCzrIidW2hg=";

  meta = {
    description = "Efficient way to filter duplicate lines from input, à la uniq";
    mainProgram = "runiq";
    homepage = "https://github.com/whitfin/runiq";
    license = lib.licenses.mit;
    maintainers = [ ];
  };
})
