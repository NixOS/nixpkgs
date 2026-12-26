{
  ant-bootstrap,
  ecj-javac-wrapper-final,
  fastjar,
  fetchurl,
  jamvm,
  lib,
  stdenvNoCC,
  stripJavaArchivesHook,
  unzip,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "ecj4";
  version = "4.2.1";

  src = fetchurl {
    url = "http://archive.eclipse.org/eclipse/downloads/drops4/R-${finalAttrs.version}-201209141800/ecjsrc-${finalAttrs.version}.jar";
    sha256 = "1x281p87m14zylvinkiz6gc23ss7pzlx419qjbql11jriwav4qfj";
  };

  unpackCmd = "unzip -qq $curSrc -d src";
  sourceRoot = "src";

  nativeBuildInputs = [
    unzip
    fastjar
    ecj-javac-wrapper-final
    stripJavaArchivesHook
  ];

  patches = [
    # `find org -type f -name '*.java'`
    ./0001-ecj4-sources.patch
    ./0002-ecj4-manifest.patch
  ];

  postPatch = ''
    # Overrides are not supported by the bootstrap JDK
    find . -type f -name '*.java' -exec sed -i 's/@Override//g' {} +
    # Need Ant classes we can't compile yet and aren't needed here
    rm org/eclipse/jdt/core/JDTCompilerAdapter.java
    rm -r org/eclipse/jdt/internal/antadapter
  '';

  dontConfigure = true;

  buildPhase = ''
    runHook preBuild

    export CLASSPATH="${jamvm}/lib/rt.jar:${ant-bootstrap}/lib/ant.jar:${ant-bootstrap}/lib/ant-launcher.jar"
    javac @sources.txt
    find . -type f -name '*.java' -delete
    rm -rf META-INF sources.txt
    fastjar cfm ecj-bootstrap.jar manifest org

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    install -Dm644 ecj-bootstrap.jar -t $out/share/java

    runHook postInstall
  '';

  meta = {
    description = "Eclipse Java compiler";
    homepage = "https://projects.eclipse.org/projects/eclipse.jdt";
    license = lib.licenses.epl10;
    platforms = lib.platforms.linux;
  };
})
