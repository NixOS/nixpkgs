{
  lib,
  stdenv,
  fetchFromGitHub,
  makeWrapper,
  zip,
  love,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "vrrtest";
  version = "2.1.1";

  src = fetchFromGitHub {
    owner = "Nixola";
    repo = "VRRTest";
    rev = "v${finalAttrs.version}";
    hash = "sha256-xosnYd55fUas3p90oWUCT5p5Y37iX2nTxkcgejYWmLE=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    makeWrapper
    zip
  ];

  buildPhase = ''
    runHook preBuild
    zip -9 -r vrrtest.love .
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    install -Dm444 -t $out/share/ vrrtest.love
    makeWrapper ${love}/bin/love $out/bin/vrrtest \
      --add-flags $out/share/vrrtest.love
    runHook postInstall
  '';

  meta = {
    description = "Tool testing variable refresh rates";
    homepage = "https://github.com/Nixola/VRRTest";
    license = lib.licenses.zlib;
    mainProgram = "vrrtest";
    maintainers = with lib.maintainers; [
      justinlime
      nivalux
    ];
    inherit (love.meta) platforms;
  };
})
