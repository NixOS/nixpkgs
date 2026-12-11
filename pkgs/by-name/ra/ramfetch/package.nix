{
  lib,
  stdenv,
<<<<<<< HEAD
<<<<<<< HEAD
  fetchgit,
=======
<<<<<<< HEAD
  fetchgit,
=======
  fetchFromCodeberg,
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  fetchFromCodeberg,
=======
  fetchgit,
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "ramfetch";
  version = "1.1.0a";

<<<<<<< HEAD
<<<<<<< HEAD
  src = fetchgit {
    url = "https://codeberg.org/jahway603/ramfetch.git";
=======
<<<<<<< HEAD
  src = fetchgit {
    url = "https://codeberg.org/jahway603/ramfetch.git";
=======
  src = fetchFromCodeberg {
    owner = "jahway603";
    repo = "ramfetch";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  src = fetchFromCodeberg {
    owner = "jahway603";
    repo = "ramfetch";
=======
  src = fetchgit {
    url = "https://codeberg.org/jahway603/ramfetch.git";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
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
