{
  lib,
  stdenv,
  fetchFromCodeberg,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "ramfetch";
  version = "1.1.0a";

  src = fetchFromCodeberg {
    owner = "jahway603";
    repo = "ramfetch";
    rev = finalAttrs.version;
    hash = "sha256-sUreZ6zm+a1N77OZszjnpS4mmo5wL1dhNGVldJCGoag=";
  };

  dontBuild = true;

  installPhase = ''
    runHook preInstall

    install -D ramfetch $out/bin/ramfetch

    runHook postInstall
  '';

  meta = {
    description = "Tool which displays memory information";
    homepage = "https://codeberg.org/jahway603/ramfetch";
    platforms = lib.platforms.linux;
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.markbeep ];
    mainProgram = "ramfetch";
  };
})
