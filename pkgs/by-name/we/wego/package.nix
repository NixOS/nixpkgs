{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "wego";
  version = "3.0";

  src = fetchFromGitHub {
    owner = "schachmat";
    repo = "wego";
    rev = finalAttrs.version;
    sha256 = "sha256-izNfqO/S+Kk0q5ZpM/APVaq6+AvdGad9WFVWJlkgNH4=";
  };

  vendorHash = "sha256-5+CmThFRLRWSc6kJEY/eiQ6LwL7LM6BLTvaIBnLXxjY=";

  meta = {
    homepage = "https://github.com/schachmat/wego";
    description = "Weather app for the terminal";
    license = lib.licenses.isc;
    mainProgram = "wego";
  };
})
