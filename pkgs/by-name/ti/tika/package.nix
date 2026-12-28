{
  lib,
  maven,
  jdk17,
  jre17_minimal,
  fetchFromGitHub,
  makeWrapper,
  unzip,
  enableGui ? true,
  enableOcr ? true,
  runCommand,
  tesseract,
  nixosTests,
}:

let
  jdk = jre17_minimal.override {
    modules = [
      "java.base"
      "java.desktop"
      "java.logging"
      "java.management"
      "java.naming"
      "java.sql"
      "jdk.charsets"
    ];
    jdk = jdk17;
  };
in
maven.buildMavenPackage rec {
  pname = "tika";
  version = "4.3.0";

  src = fetchFromGitHub {
    owner = "apache";
    repo = "tika";
    tag = version;
    hash = "sha256-CHRRwktbl51Wes8jPFDF4KQLweA6CLwCxbl4kl8hByc=";
  };

  buildOffline = true;

  manualMvnArtifacts = [
    "com.google.errorprone:error_prone_annotations:2.21.1"
    "com.google.googlejavaformat:google-java-format:1.28.0"
    "org.apache.apache.resources:apache-jar-resource-bundle:1.8"
    "xerces:xercesImpl:2.12.2"
    "xml-apis:xml-apis:2.0.2"
  ];

  mvnJdk = jdk17;
  mvnHash = "sha256-JcYoaZ6Yk2vaY/JTCnk8kjIiWKiyvAcSMlDOP77YycA=";

  mvnParameters = toString [
    "-DskipTests=true" # skip tests (out of memory exceptions)
    "-Dreadability.skipUpstreamTests=true" # skip downloading optional readability test pages
    "-Dossindex.skip" # skip dependency with vulnerability (recommended by upstream)
    "-am"
    # avoid tika-grpc which requires some extra dependencies and some file generation
    "-pl :tika-server-standard${lib.optionalString enableGui ",:tika-app"}"
  ];

  nativeBuildInputs = [
    makeWrapper
    unzip
  ];

  installPhase =
    let
      flags = "--add-opens java.base/jdk.internal.ref=ALL-UNNAMED --add-opens java.base/java.nio=ALL-UNNAMED";

      binPath = lib.makeBinPath (
        [
          (runCommand "jdk-tika"
            {
              nativeBuildInputs = [ makeWrapper ];
            }
            ''
              makeWrapper ${jdk}/bin/java $out/bin/java \
                --add-flags "${flags}"
            ''
          )
        ]
        ++ lib.optionals enableOcr [ tesseract ]
      );
    in
    ''
      runHook preInstall

      mkdir -p $out/share/tika
    ''
    + lib.optionalString enableGui ''
      unzip -q tika-app/target/tika-app-${version}.zip -d $out/share/tika/app
      makeWrapper ${jdk}/bin/java $out/bin/tika-app \
          --add-flags "${flags} -jar $out/share/tika/app/tika-app-${version}.jar"
    ''
    + ''
      unzip -q tika-server/tika-server-standard/target/tika-server-standard-${version}.zip -d $out/share/tika/server
      makeWrapper ${jdk}/bin/java $out/bin/tika-server \
          --prefix PATH : ${binPath} \
          --add-flags "-jar $out/share/tika/server/tika-server-standard-${version}.jar"

      runHook postInstall
    '';

  passthru.tests = {
    inherit (nixosTests) tika;
  };

  meta = {
    changelog = "https://github.com/apache/tika/blob/${src.rev}/CHANGES.txt";
    description = "Toolkit for extracting metadata and text from over a thousand different file types";
    longDescription = ''
      The Apache Tika™ toolkit detects and extracts metadata and text
      from over a thousand different file types (such as PPT, XLS, and PDF).
      All of these file types can be parsed through a single interface,
      making Tika useful for search engine indexing, content analysis,
      translation, and much more.
    '';
    homepage = "https://tika.apache.org";
    license = lib.licenses.asl20;
    mainProgram = "tika-server";
    maintainers = with lib.maintainers; [ tomasajt ];
    sourceProvenance = with lib.sourceTypes; [
      fromSource
      binaryBytecode # maven dependencies
    ];
  };
}
