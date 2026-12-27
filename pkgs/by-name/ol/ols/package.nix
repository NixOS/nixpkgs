{
  fetchFromGitHub,
  lib,
  makeBinaryWrapper,
  odin,
  stdenv,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "ols";
  version = "dev-2026-12";

  src = fetchFromGitHub {
    owner = "DanielGavin";
    repo = "ols";
    tag = finalAttrs.version;
    hash = "sha256-sJmmpjAgw2+W3uBAcfOXyqaNmBX/vMIRmFdh3HkwJAM=";
  };

  patches = [
    ./odin-2026-12a-compat.patch
  ];

  postPatch = ''
    substituteInPlace build.sh \
      --replace-fail "-microarch:native" ""
    patchShebangs build.sh odinfmt.sh
  '';

  nativeBuildInputs = [ makeBinaryWrapper ];

  buildInputs = [ odin ];

  buildPhase = ''
    runHook preBuild

    ./build.sh && ./odinfmt.sh

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    install -Dm755 ols odinfmt -t $out/bin/
    wrapProgram $out/bin/ols \
      --set-default ODIN_ROOT ${odin}/share \
      --set-default OLS_BUILTIN_FOLDER ${odin}/share/base/builtin

    runHook postInstall
  '';

  meta = {
    inherit (odin.meta) platforms;
    description = "Language server for the Odin programming language";
    homepage = "https://github.com/DanielGavin/ols";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      astavie
      atomicptr
      yvnth
    ];
    mainProgram = "ols";
  };
})
