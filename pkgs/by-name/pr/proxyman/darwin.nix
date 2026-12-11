{
  stdenvNoCC,
  fetchurl,
  _7zz,
  makeWrapper,
  pname,
  updateScript,
  meta,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  inherit pname;
<<<<<<< HEAD
<<<<<<< HEAD
  version = "26.5.1";
=======
<<<<<<< HEAD
  version = "26.5.1";
=======
  version = "26.7.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "26.7.0";
=======
  version = "26.5.1";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  # Keep update tools from treating the wrapper as the source package.
  pos = __curPos;

  src = fetchurl {
    url = "https://github.com/ProxymanApp/Proxyman/releases/download/${finalAttrs.version}/Proxyman_${finalAttrs.version}.dmg";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-MaAsGEpECuwRoT2XGjLl/Ziv9isFjKxOZ1aIdFLEtqA=";
=======
<<<<<<< HEAD
    hash = "sha256-MaAsGEpECuwRoT2XGjLl/Ziv9isFjKxOZ1aIdFLEtqA=";
=======
    hash = "sha256-0bKqKBPbXyBHh8N89WOwithr/mcPaZP2ZZ7fNBohFU0=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-0bKqKBPbXyBHh8N89WOwithr/mcPaZP2ZZ7fNBohFU0=";
=======
    hash = "sha256-MaAsGEpECuwRoT2XGjLl/Ziv9isFjKxOZ1aIdFLEtqA=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  sourceRoot = ".";

  nativeBuildInputs = [
    _7zz
    makeWrapper
  ];

  installPhase = ''
    runHook preInstall

    mkdir -p $out/Applications
    cp -R Proxyman.app $out/Applications
    makeWrapper $out/Applications/Proxyman.app/Contents/MacOS/Proxyman $out/bin/proxyman

    runHook postInstall
  '';

  dontFixup = true;

  passthru = {
    inherit updateScript;
  };

  meta = meta // {
    changelog = "https://proxyman.com/changelog";
    platforms = [ "aarch64-darwin" ];
  };
})
