{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "pgmetrics";
  version = "1.20.1";

  src = fetchFromGitHub {
    owner = "rapidloop";
    repo = "pgmetrics";
    rev = "v${finalAttrs.version}";
    sha256 = "sha256-tKVl2Clvc8MC8MTxk0/XL5tSzKkeO1FgciPbDip9pQg=";
  };

  vendorHash = "sha256-BawVzTRDAjNlLvuy4rGPhveSai95H3+vciS+pHU2imw=";

  doCheck = false;

  ldflags = [
    "-s"
    "-w"
    "-X main.version=${finalAttrs.version}"
  ];

  meta = {
    homepage = "https://pgmetrics.io/";
    description = "Collect and display information and stats from a running PostgreSQL server";
    license = lib.licenses.asl20;
    maintainers = [ ];
    mainProgram = "pgmetrics";
  };
})
