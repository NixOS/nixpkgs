{
  lib,
  rustPlatform,
  fetchFromGitHub,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "toast";
  version = "0.48.2";

  src = fetchFromGitHub {
    owner = "stepchowfun";
    repo = "toast";
    rev = "v${finalAttrs.version}";
    sha256 = "sha256-TjECUGUBZhm7cFPDkAjN5gV518qrQBDOup8FuhhVsuY=";
  };

  cargoHash = "sha256-MaMXG7cRcfaVjjD7j0iXnbJCgXu8SO4NT2Qw7rsWaPQ=";

  checkFlags = [ "--skip=format::tests::code_str_display" ]; # fails

  meta = {
    description = "Containerize your development and continuous integration environments";
    mainProgram = "toast";
    homepage = "https://github.com/stepchowfun/toast";
    license = lib.licenses.mit;
    maintainers = [ ];
  };
})
