{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  buildNpmPackage,
  nodejs_22,
  gradle_8,
  jdk17,
  jre17_minimal,
  makeWrapper,
  nixosTests,
}:
let
  version = "0.90.5";

  src = fetchFromGitHub {
    owner = "bayang";
    repo = "jelu";
    tag = "v${version}";
    hash = "sha256-1ZO5Q68JyZZV/96R/U1CwiB6XOvYSSgYbVmKQ40QDts=";
  };

  frontend = buildNpmPackage {
    pname = "jelu-frontend";
    inherit version;

    src = "${src}/src/jelu-ui";

    nodejs = nodejs_22;
    npmDepsHash = "sha256-GusoqKGLk9DYxLyxa8DI3R7czjidOhHeijALs1Xu4Sk=";

    installPhase = ''
      runHook preInstall

      mkdir -p $out
      cp -r dist/. $out/

      runHook postInstall
    '';
  };

  gradle = gradle_8.override {
    java = jdk17;
  };

  jre = jre17_minimal.override {
    modules = [
      "java.base"
      "java.compiler"
      "java.desktop"
      "java.instrument"
      "java.logging"
      "java.management"
      "java.naming"
      "java.net.http"
      "java.prefs"
      "java.scripting"
      "java.security.jgss"
      "java.sql"
      "java.sql.rowset"
      "java.transaction.xa"
      "java.xml"
      "jdk.charsets"
      "jdk.crypto.ec"
      "jdk.localedata"
      "jdk.management"
      "jdk.net"
      "jdk.unsupported"
    ];
  };
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "jelu";
  inherit version src;

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    gradle
    makeWrapper
  ];

  mitmCache = gradle.fetchDeps {
    inherit (finalAttrs) pname;
    data = ./deps.json;
  };

  __darwinAllowLocalNetworking = true;

  # Work around a Darwin sandbox regression affecting Gradle daemon connections.
  # See nixpkgs commit 89aec6e40d75e8d8734639e40840f3c7e66303e1.
  sandboxProfile = lib.optionalString stdenvNoCC.buildPlatform.isDarwin ''
    (allow network* (local ip))
  '';

  gradleBuildTask = "bootJar";

  doCheck = true;

  # Remove the build timestamp for reproducible builds.
  postPatch = ''
    substituteInPlace build.gradle.kts \
      --replace-fail 'buildInfo()' 'buildInfo { excludes.set(setOf("time")) }'
  '';

  preBuild = ''
    mkdir -p src/main/resources/public
    cp -r ${frontend}/. src/main/resources/public/
    chmod -R u+w src/main/resources/public
  '';

  installPhase = ''
    runHook preInstall

    install -Dm444 build/libs/jelu-${finalAttrs.version}.jar \
      $out/share/jelu/jelu.jar

    makeWrapper ${lib.getExe jre} $out/bin/jelu \
      --add-flags "-jar $out/share/jelu/jelu.jar" \
      --set JAVA_HOME ${jre}

    runHook postInstall
  '';

  passthru = {
    inherit frontend;

    tests = {
      inherit (nixosTests) jelu;
    };
  };

  meta = {
    description = "Self-hosted read and to-read list book tracker";
    longDescription = ''
      Jelu is a self-hosted book tracking application that allows you to track
      what you have read, what you are reading, and what you want to read.
      It provides an alternative to online services like Goodreads, giving you
      full control over your reading data.
    '';
    homepage = "https://github.com/bayang/jelu";
    changelog = "https://github.com/bayang/jelu/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ m0streng0 ];
    platforms = lib.intersectLists jdk17.meta.platforms gradle.meta.platforms;
    sourceProvenance = with lib.sourceTypes; [
      fromSource
      binaryBytecode
      binaryNativeCode
    ];
    mainProgram = "jelu";
  };
})
