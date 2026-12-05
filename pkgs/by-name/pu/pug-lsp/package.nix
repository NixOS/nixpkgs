{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:
buildGoModule rec {
  pname = "pug-lsp";
  version = "0.1.0";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "opa-oz";
    repo = "pug-lsp";
    rev = "v${version}";
    hash = "sha256-H9kw81Y3ZiwV2CcFUwjLHigr6F0pFxKUPIPiM7JQLk4=";
  };

  vendorHash = "sha256-WQS8yx2g1j30SpBTCIIpbpHiPW4n2XqT4tnJtY9FQxA=";

  meta = {
    homepage = "https://github.com/opa-oz/pug-lsp";
    description = "An implementation of the Language Protocol Server for Pug.js";
    license = lib.licenses.mit;
    mainProgram = "pug-lsp";
    maintainers = with lib.maintainers; [ mathys-gasnier ];
  };
}
