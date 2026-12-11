{
  pname,
  version,
  meta,

  lib,
  fetchurl,
  stdenvNoCC,

  # nativeBuildInputs
  makeBinaryWrapper,
  undmg,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  inherit pname version;

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchurl {
    url = "https://github.com/localsend/localsend/releases/download/v${finalAttrs.version}/LocalSend-${finalAttrs.version}.dmg";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-k6uITCcDoPq9cmEQl7JhbA3vhsQlbOoq3XoP823Xazo=";
=======
<<<<<<< HEAD
    hash = "sha256-k6uITCcDoPq9cmEQl7JhbA3vhsQlbOoq3XoP823Xazo=";
=======
    hash = "sha256-kucL75pSFiPejiV1/i8gkucucvp8VIK4tNs85qZkm4w=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-kucL75pSFiPejiV1/i8gkucucvp8VIK4tNs85qZkm4w=";
=======
    hash = "sha256-k6uITCcDoPq9cmEQl7JhbA3vhsQlbOoq3XoP823Xazo=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  nativeBuildInputs = [
    makeBinaryWrapper
    undmg
  ];

  sourceRoot = ".";

  installPhase = ''
    runHook preInstall

    mkdir -p $out/Applications
    cp -r LocalSend.app $out/Applications

    makeWrapper $out/Applications/LocalSend.app/Contents/MacOS/LocalSend $out/bin/localsend

    runHook postInstall
  '';

  meta = meta // {
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    mainProgram = "localsend";
    platforms = [ "aarch64-darwin" ];
  };
})
