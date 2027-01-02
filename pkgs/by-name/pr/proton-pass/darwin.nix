{
  stdenv,
  undmg,
  bashNonInteractive,
  pname,
  version,
  passthru,
  meta,
}:

stdenv.mkDerivation (finalAttrs: {
  inherit
    pname
    version
    passthru
    meta
    ;

  src = passthru.sources.${stdenv.hostPlatform.system};

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [ undmg ];

  buildInputs = [ bashNonInteractive ]; # Shebang of uninstall.sh

  sourceRoot = ".";

  installPhase = ''
    runHook preInstall

    mkdir -p $out/Applications
    cp -r *.app $out/Applications

    runHook postInstall
  '';
})
