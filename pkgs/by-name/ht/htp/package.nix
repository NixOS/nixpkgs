{
  lib,
  stdenv,
  fetchzip,
  versionCheckHook,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "htp";
  version = "1.19";

  src = fetchzip {
    url = "https://downloads.sourceforge.net/project/htp/htp/${finalAttrs.version}/htp-${finalAttrs.version}.tar.gz";
    hash = "sha256-LVGwfLfkd2rj3cLOZA46TsJmiGWspOs8N5gITyS6pSM=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  enableParallelBuilding = true;
  buildFlags = [ "src/htp" ];

  doCheck = true;

  installTargets = [ "install-bin" ];
  installFlags = [ "prefix=${placeholder "out"}" ];

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "--help";

  meta = {
    description = "HTML pre-processor";
    homepage = "https://htp.sourceforge.net/";
    license = lib.licenses.clArtistic;
    mainProgram = "htp";
    platforms = lib.platforms.unix;
    maintainers = [ lib.maintainers.vsannier ];
  };
})
