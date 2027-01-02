{
  lib,
  fetchFromGitHub,
  stdenvNoCC,
  python3Packages,
  unstableGitUpdater,
}:
let
  inherit (python3Packages) mkdocs mkdocs-material;
in
stdenvNoCC.mkDerivation {
  pname = "internalallthethings";
  version = "0-unstable-2026-12-05";

  src = fetchFromGitHub {
    owner = "swisskyrepo";
    repo = "InternalAllTheThings";
    rev = "67e02bd4242cca5bcd6ec7cf182a5ddb2e152f39";
    hash = "sha256-q9Lylkki0kMBPN4zMhcrXOChArM682z11R0zRDRbfcY=";
  };

  patches = [ ./mkdocs.patch ];

  nativeBuildInputs = [
    mkdocs
    mkdocs-material
  ];

  outputs = [
    "out"
    "doc"
  ];

  buildPhase = ''
    mkdocs build
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p $doc/share/internalallthethings
    cp -r site/* $doc/share/internalallthethings

    mkdir -p $out/share/internalallthethings
    rm -r mkdocs.yml site
    cp -r * $out/share/internalallthethings
    runHook postInstall
  '';

  passthru.updateScript = unstableGitUpdater { };

  meta = {
    homepage = "https://github.com/swisskyrepo/InternalAllTheThings";
    description = "Active Directory and Internal Pentest Cheatsheets";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ felbinger ];
    platforms = mkdocs.meta.platforms;
    sourceProvenance = with lib.sourceTypes; [ fromSource ];
  };
}
