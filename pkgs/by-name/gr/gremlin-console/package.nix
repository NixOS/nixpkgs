{
  fetchzip,
  lib,
  stdenv,
  makeWrapper,
  openjdk11,
  openjdk17,
}:
let
  openjdk = if lib.meta.availableOn stdenv.hostPlatform openjdk11 then openjdk11 else openjdk17;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "gremlin-console";
  version = "3.8.2";
  src = fetchzip {
    url = "https://downloads.apache.org/tinkerpop/${finalAttrs.version}/apache-tinkerpop-gremlin-console-${finalAttrs.version}-bin.zip";
    sha256 = "sha256-U2sorMLLFcYV9dRX64uHR+eUu92ZmxhYgOK4CBsL5YE=";
  };

  nativeBuildInputs = [ makeWrapper ];

  installPhase = ''
    runHook preInstall
    mkdir -p $out/opt
    cp -r ext lib $out/opt/
    install -D bin/gremlin.sh $out/opt/bin/gremlin-console
    makeWrapper $out/opt/bin/gremlin-console $out/bin/gremlin-console \
      --prefix PATH ":" "${openjdk}/bin/" \
      --set CLASSPATH "$out/opt/lib/"
    runHook postInstall
  '';

  meta = {
    homepage = "https://tinkerpop.apache.org/";
    description = "Console of the Apache TinkerPop graph computing framework";
    license = lib.licenses.asl20;
    maintainers = [ lib.maintainers.lewo ];
    platforms = lib.platforms.all;
    mainProgram = "gremlin-console";
  };
})
