{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "jqp";
  version = "0.9.0";

  src = fetchFromGitHub {
    owner = "noahgorstein";
    repo = "jqp";
    rev = "v${finalAttrs.version}";
    sha256 = "sha256-UUqwd3K2yzKIgjsWI8/jz9ZXWkTiBebTyR199h4NLMY=";
  };

  vendorHash = "sha256-xBabPXz2rp30RV5VdgPKauay0P2wxDesGkedyYbNy7U=";

  subPackages = [ "." ];

  meta = {
    description = "TUI playground to experiment with jq";
    mainProgram = "jqp";
    homepage = "https://github.com/noahgorstein/jqp";
    license = lib.licenses.mit;
    maintainers = [ ];
  };
})
