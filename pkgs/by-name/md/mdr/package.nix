{
  lib,
  fetchFromGitHub,
  buildGoModule,
}:

buildGoModule (finalAttrs: {
  pname = "mdr";
  version = "0.3.0";

  src = fetchFromGitHub {
    owner = "MichaelMure";
    repo = "mdr";
    rev = "v${finalAttrs.version}";
    sha256 = "sha256-A88/7YOGOcux96gTqlU/tIJRKfG6DVStXkLc6D7IEFY=";
  };

  vendorHash = "sha256-2z0uQE0eZci+2tlEOMwy+vNaoXiZPgvw6E+XW+o3OHw=";

  ldflags = [
    "-s"
    "-w"
    "-X main.GitCommit=${finalAttrs.src.rev}"
    "-X main.GitLastTag=${finalAttrs.version}"
    "-X main.GitExactTag=${finalAttrs.version}"
  ];

  meta = {
    description = "MarkDown Renderer for the terminal";
    homepage = "https://github.com/MichaelMure/mdr";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.matthiasbeyer ];
    mainProgram = "mdr";
  };
})
