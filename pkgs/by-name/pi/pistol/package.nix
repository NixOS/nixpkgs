{
  lib,
  buildGoModule,
  fetchFromGitHub,
  file,
  installShellFiles,
  asciidoctor,
}:

buildGoModule (finalAttrs: {
  pname = "pistol";
  version = "0.6.1";

  src = fetchFromGitHub {
    owner = "doronbehar";
    repo = "pistol";
    rev = "v${finalAttrs.version}";
    sha256 = "sha256-YZy1WBrOopO4eHSAauyjjZ9y292AQP4uLuSOUa7t7EI=";
  };

  vendorHash = "sha256-s+odFf1zNsryDhWLfq2n0JDFqufCdvKO2K9aBWF0zHE=";

  doCheck = false;

  subPackages = [ "cmd/pistol" ];

  buildInputs = [
    file
  ];
  nativeBuildInputs = [
    installShellFiles
    asciidoctor
  ];
  postInstall = ''
    make manpage
    installManPage pistol.1
  '';

  ldflags = [
    "-s"
    "-w"
    "-X main.Version=${finalAttrs.version}"
  ];

  meta = {
    description = "General purpose file previewer designed for Ranger, Lf to make scope.sh redundant";
    homepage = "https://github.com/doronbehar/pistol";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ doronbehar ];
    mainProgram = "pistol";
  };
})
