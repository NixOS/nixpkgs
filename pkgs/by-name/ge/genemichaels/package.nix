{
  lib,
  rustPlatform,
  fetchCrate,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "genemichaels";
  version = "0.15.1";

  src = fetchCrate {
    inherit (finalAttrs) pname version;
    hash = "sha256-JB5i7n4S5WWgd71wapjypscyAEcR8rJJV2o7/eJErn8=";
  };

  cargoHash = "sha256-TGopXxvapSfvVQcP8vGz2yrawIjvwAMaN9h5NBKQQoA=";

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Even formats macros";
    homepage = "https://github.com/andrewbaxter/genemichaels";
    license = lib.licenses.isc;
    maintainers = with lib.maintainers; [ djacu ];
    mainProgram = "genemichaels";
  };
})
