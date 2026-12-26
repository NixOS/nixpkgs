{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  python3Packages,
  installFonts,
}:

stdenvNoCC.mkDerivation {
  pname = "yanone-kaffeesatz";
  version = "2.003-unstable-2023-12-13";

  outputs = [
    "out"
    "webfont"
  ];

  src = fetchFromGitHub {
    owner = "yanone";
    repo = "kaffeesatz";
    rev = "104c0ced99e8390bf5b138c5ca6065c0f5fcc333";
    hash = "sha256-iOTehvcM4RdDz0HF4AW6mOjOGfAa40HeuwUo847Ph1M=";
  };

  strictDeps = true;

  nativeBuildInputs = [
    installFonts
    python3Packages.gftools
  ];

  env.PROTOCOL_BUFFERS_PYTHON_IMPLEMENTATION = "python";

  buildPhase = ''
    runHook preBuild
    # Remove prebuilt fonts
    rm -r fonts
    gftools builder sources/config.yaml
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    runHook postInstall
  '';

  meta = {
    description = "Free font classic";
    maintainers = with lib.maintainers; [
      mt-caret
      pancaek
    ];
    platforms = with lib.platforms; all;
    homepage = "https://yanone.de";
    license = lib.licenses.ofl;
  };
}
