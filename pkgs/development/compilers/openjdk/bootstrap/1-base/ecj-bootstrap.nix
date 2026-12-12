{
  ant-bootstrap,
  fastjar,
  fetchurl,
  jamvm-1-bootstrap,
  jikes,
  lib,
  stdenvNoCC,
  stripJavaArchivesHook,
  unzip,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "ecj-bootstrap";
  version = "3.2.2";

  src = fetchurl {
    url = "http://archive.eclipse.org/eclipse/downloads/drops/R-${finalAttrs.version}-200702121330/ecjsrc.zip";
    sha256 = "05hj82kxd23qaglsjkaqcj944riisjha7acf7h3ljhrjyljx8307";
  };

  sourceRoot = ".";

  patches = [
    # `find org -type f -name '*.java'`
    ./0001-ecj-sources.patch
    ./0002-ecj-manifest.patch
  ];

  nativeBuildInputs = [
    unzip
    fastjar
    jikes
    stripJavaArchivesHook
  ];

  dontConfigure = true;

  buildPhase = ''
    runHook preBuild

    # rt.jar
    export CLASSPATH="${jamvm-1-bootstrap}/lib/rt.jar:${
      lib.concatMapStringsSep ":" (j: "${ant-bootstrap}/lib/${j}") [
        "ant.jar"
        "ant-launcher.jar"
      ]
    }"

    # Classes and the .properties/.rsc resources ECJ loads at runtime
    jikes -nowarn @sources.txt
    fastjar cvfm ecj-bootstrap.jar manifest org > /dev/null

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    install -Dm644 ecj-bootstrap.jar -t $out/share/java

    runHook postInstall
  '';

  meta = {
    description = "Eclipse Java development tools core batch compiler";
    homepage = "https://eclipse.org";
    maintainers = [ ];
    license = lib.licenses.epl10;
    platforms = lib.platforms.unix;
  };
})
