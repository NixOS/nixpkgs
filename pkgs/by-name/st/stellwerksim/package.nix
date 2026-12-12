{
  lib,
  stdenvNoCC,
  fetchurl,
  jdk25,
  makeWrapper,

  libbsd,
  libmd,
  libx11,
  libxau,
  libxcb,
  libxdmcp,
  libxext,
  libxi,
  libxrender,
  libxtst,
  wayland,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "stellwerksim";
  version = "1.0.2";

  src = fetchurl {
    url = "https://www.stellwerksim.de/launcher/StellwerkSim-${finalAttrs.version}.jar";
    hash = "sha256-frceBmAvC9iZSLP6dqNXZuTci/2JzJIpzfIWUbsl/CI=";
  };

  dontUnpack = true;

  nativeBuildInputs = [ makeWrapper ];
  buildInputs = [
    libbsd
    libmd
    libx11
    libxau
    libxcb
    libxdmcp
    libxext
    libxi
    libxrender
    libxtst
    wayland
  ];
  installPhase = ''
    runHook preInstall
    mkdir -p "$out/share/stellwerksim"
    install -m 644 $src -T "$out/share/stellwerksim/StellwerkSim-${finalAttrs.version}.jar"
    makeWrapper ${lib.getExe jdk25} "$out/bin/StellwerkSim" \
      --add-flags "-jar $out/share/stellwerksim/StellwerkSim-${finalAttrs.version}.jar"
    runHook postInstall
  '';

  meta = {
    description = "Simulation von Gleisbildstellwerken";
    homepage = "https://www.stellwerksim.de/";
    mainProgram = "StellwerkSim";
    license = lib.licenses.unfree;
    maintainers = with lib.maintainers; [ libewa ];
  };
  strictDeps = true;
  __structuredAttrs = true;
})
