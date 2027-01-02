{
  fetchurl,
  jamvm-1-bootstrap,
  jikes,
  lib,
  stdenvNoCC,
  stripJavaArchivesHook,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "ant";
  # Ant 1.10.x and 1.9.x cannot be used because they respectively require Java 8
  # and generics support. 1.8.4 is the last version that only uses features that
  # Jikes supports.
  version = "1.8.4";

  src = fetchurl {
    url = "mirror://apache/ant/source/apache-ant-${finalAttrs.version}-src.tar.bz2";
    sha256 = "1cg0lga887qz5iizh6mlkxp01lciymrhmp7wzxpl6zpnldxmzrjx";
  };

  patches = [
    ./0001-ant-fix-JamVM-build-freeze.patch
    ./0002-ant-disable-testing.patch
  ];

  nativeBuildInputs = [
    jamvm-1-bootstrap
    jikes
    stripJavaArchivesHook
  ];

  env = {
    JAVA_HOME = jamvm-1-bootstrap;
    JAVACMD = lib.getExe jamvm-1-bootstrap;
    JAVAC = lib.getExe jikes;
    CLASSPATH = "${jamvm-1-bootstrap}/lib/rt.jar";
    # Use jikes for <javac> tasks
    ANT_OPTS = "-Dbuild.compiler=jikes";
    BOOTJAVAC_OPTS = "-nowarn";
  };

  dontConfigure = true;

  buildPhase = ''
    runHook preBuild

    export HOME="$TMPDIR"
    touch "$HOME/.ant.properties"
    bash bootstrap.sh

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    cp -r bootstrap $out

    runHook postInstall
  '';

  meta = {
    description = "Java applications builder tool";
    homepage = "https://ant.apache.org/";
    maintainers = [ ];
    license = lib.licenses.asl20;
    platforms = lib.platforms.linux;
  };
})
