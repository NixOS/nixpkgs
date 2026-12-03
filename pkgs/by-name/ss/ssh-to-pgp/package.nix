{
  lib,
  fetchFromGitHub,
  buildGoModule,
  gnupg,
}:

buildGoModule (finalAttrs: {
  pname = "ssh-to-pgp";
  version = "1.1.7";

  src = fetchFromGitHub {
    owner = "Mic92";
    repo = "ssh-to-pgp";
    rev = finalAttrs.version;
    sha256 = "sha256-qdwvklrl4YFItW7j8o/2Y3oNau5hesSEKS60ag7j2aw=";
  };

  vendorHash = "sha256-e+ZYiMMmUPIrjr8nTHPZ68dgm/TEffDPv+c3acsoxH4=";

  nativeCheckInputs = [ gnupg ];
  checkPhase = ''
    HOME=$TMPDIR go test .
  '';

  doCheck = true;

  meta = {
    description = "Convert ssh private keys to PGP";
    mainProgram = "ssh-to-pgp";
    homepage = "https://github.com/Mic92/ssh-to-pgp";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ mic92 ];
  };
})
