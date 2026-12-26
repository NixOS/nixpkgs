{
  lib,
  stdenvNoCC,
  fetchurl,
  makeBinaryWrapper,
  javaPackages,
}:
let
  jre = javaPackages.compiler.temurin-bin.jre-25;
in
stdenvNoCC.mkDerivation rec {
  pname = "bluemap";
  version = "5.31";

  src = fetchurl {
    url = "https://github.com/BlueMap-Minecraft/BlueMap/releases/download/v${version}/BlueMap-${version}-cli.jar";
    hash = "sha256-6arg+9WKtznh5OHz+A/SYDTUnqXoB+3fVibL4UZR+mc=";
  };

  dontUnpack = true;

  nativeBuildInputs = [ makeBinaryWrapper ];

  installPhase = ''
    runHook preInstall
    makeBinaryWrapper ${jre}/bin/java $out/bin/bluemap \
      --add-flags "-jar $src" \
      --set-default BLUEMAP_COMMAND bluemap
    runHook postInstall
  '';

  meta = {
    description = "3D minecraft map renderer";
    homepage = "https://bluemap.bluecolored.de/";
    sourceProvenance = with lib.sourceTypes; [ binaryBytecode ];
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      dandellion
      h7x4
    ];
    mainProgram = "bluemap";
  };
}
