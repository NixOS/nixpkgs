{
  lib,
  maven,
  perl,
  jdk11,
  python3,
  runCommand,
  fetchFromGitHub,
  makeWrapper,
  makeDesktopItem,
  copyDesktopItems,
}:

# the buildnumber-maven-plugin needs a git checkout to extract the SCM
# revision, which is not available in a fetched source tree
let
  injectBuildNumber = scmCommit: ''
    perl -0777 -pi -e 's/\s*<plugin>\s*<groupId>org\.codehaus\.mojo<\/groupId>\s*<artifactId>buildnumber-maven-plugin<\/artifactId>.*?<\/plugin>//s' pom.xml
    substituteInPlace pom.xml \
      --replace-fail "<project.build.sourceEncoding>UTF-8</project.build.sourceEncoding>" "<project.build.sourceEncoding>UTF-8</project.build.sourceEncoding><buildNumber>${scmCommit}</buildNumber>"
  '';

  # OpenWebStart is built against the `icedtea-web-all-dependencies` fat jar,
  # which is not published to any Maven repository (OpenWebStart issue #643):
  # upstream builds it from the IcedTea-Web source tree first.
  icedtea-web = maven.buildMavenPackage (finalAttrs: {
    pname = "icedtea-web";
    version = "2.0.0-alpha36";

    src = fetchFromGitHub {
      owner = "AdoptOpenJDK";
      repo = "IcedTea-Web";
      tag = "icedtea-web-${finalAttrs.version}";
      hash = "sha256-x3ge5vwLXlDrlkKbUBk6M4taBCpbFD0j2b1wmFTt8vU=";
    };

    mvnHash = "sha256-3yd2aOUhY6wJPJgxWfeggOxK6RYWfTxTs+jUxiD2fwU=";
    mvnJdk = jdk11;

    # commit the tag icedtea-web-2.0.0-alpha36 points at
    scmCommit = "ca7af33";

    # only build the modules required for the fat jar: the full reactor also
    # builds native (rust/shell) launchers, the browser integration and
    # integration tests, none of which OpenWebStart uses
    postPatch = ''
      substituteInPlace pom.xml \
        --replace-fail "<module>artifact-no-dependencies</module>" "" \
        --replace-fail "<module>integration</module>" "" \
        --replace-fail "<module>clients</module>" "" \
        --replace-fail "<module>launchers</module>" ""
      ${injectBuildNumber finalAttrs.scmCommit}
    '';

    doCheck = false;

    nativeBuildInputs = [
      perl
      python3
    ];

    installPhase = ''
      runHook preInstall
      jar=$(ls artifact-all-dependencies/target/icedtea-web-all-dependencies-*.jar | grep -v sources | head -n 1)
      install -Dm644 "$jar" $out/share/java/icedtea-web-all-dependencies-${finalAttrs.version}.jar
      python3 - "$out/share/java/icedtea-web-all-dependencies-${finalAttrs.version}.jar" <<'PYEOF'
      import sys, os, re, zipfile
      path = sys.argv[1]
      fixed = (1980, 1, 1, 0, 0, 0)
      tmp = path + ".tmp"
      with zipfile.ZipFile(path) as zin, zipfile.ZipFile(tmp, "w") as zout:
          for item in sorted(zin.infolist(), key=lambda i: i.filename):
              data = zin.read(item.filename)
              if item.filename == "META-INF/MANIFEST.MF":
                  data = re.sub(rb"(?m)^Build-Time:[^\r\n]*\r?\n", b"", data)
              entry = zipfile.ZipInfo(item.filename, date_time=fixed)
              entry.compress_type = item.compress_type
              entry.external_attr = item.external_attr
              entry.create_system = item.create_system
              zout.writestr(entry, data)
      os.replace(tmp, path)
      PYEOF
      runHook postInstall
    '';

    meta = {
      description = "IcedTea-Web 2.x fat jar, the Java Web Start (JNLP) core used by OpenWebStart";
      homepage = "https://github.com/AdoptOpenJDK/IcedTea-Web";
      changelog = "https://github.com/AdoptOpenJDK/IcedTea-Web/releases/tag/icedtea-web-${finalAttrs.version}";
      license = lib.licenses.WITH lib.licenses.gpl2Only lib.licenses.classpathException20;
      platforms = lib.platforms.linux;
      sourceProvenance = with lib.sourceTypes; [
        fromSource
        binaryBytecode # maven dependencies
      ];
    };
  });
in

maven.buildMavenPackage (finalAttrs: {
  pname = "openwebstart";
  version = "1.14.1";
  src = fetchFromGitHub {
    owner = "karakun";
    repo = "OpenWebStart";
    tag = "v${finalAttrs.version}";
    hash = "sha256-gFYs4UjIOA0/7RFbOTpbhqjq6zheTLAngiqpl1akk48=";
  };
  mvnHash = "sha256-feggSG6tf83Oof72T4puUmmWur+rHXyxrEwfrmM50Z8=";
  mvnJdk = jdk11;
  scmCommit = "3ac3e545";
  buildOffline = true;
  mvnFetchExtraArgs = {
    preBuild = ''
      placeholder=$(mktemp -d)/icedtea-web-placeholder.jar
      python3 - "$placeholder" <<'PYEOF'
      import sys, zipfile
      with zipfile.ZipFile(sys.argv[1], "w") as jar:
          info = zipfile.ZipInfo("META-INF/MANIFEST.MF", date_time=(1980, 1, 1, 0, 0, 0))
          jar.writestr(info, "Manifest-Version: 1.0\n")
      PYEOF
      mvn -B install:install-file \
        -DgroupId=net.adoptopenjdk \
        -DartifactId=icedtea-web-all-dependencies \
        -Dversion=${icedtea-web.version} \
        -Dpackaging=jar \
        -Dfile="$placeholder" \
        -Dmaven.repo.local=$out/.m2
    '';
    postInstall = ''
      find $out -name maven-metadata-local.xml -delete
    '';
  };
  afterDepsSetup = ''
    mvn -B install:install-file \
      -DgroupId=net.adoptopenjdk \
      -DartifactId=icedtea-web-all-dependencies \
      -Dversion=${icedtea-web.version} \
      -Dpackaging=jar \
      -Dfile=${icedtea-web}/share/java/icedtea-web-all-dependencies-${icedtea-web.version}.jar \
      -Dmaven.repo.local=$(pwd)/.m2
  '';
  postPatch = ''
    # the documentation module builds AsciiDoc guides that are published
    # online anyway (and pulls in a large asciidoctor toolchain)
    substituteInPlace pom.xml \
      --replace-fail "<module>documentation</module>" ""
    ${injectBuildNumber finalAttrs.scmCommit}
  '';

  doCheck = false;
  nativeBuildInputs = [
    perl
    python3
    makeWrapper
    copyDesktopItems
  ];

  installPhase = ''
    runHook preInstall
    jar=$(ls openwebstart/target/openwebstart-*.jar | grep -v sources | head -n 1)
    install -Dm644 "$jar" $out/share/openwebstart/openwebstart.jar
    for size in 16 24 32 48 64 96 128 256 512; do
      icon="openwebstart/src/main/resources/com/openwebstart/ui/app-$size.png"
      if [ -f "$icon" ]; then
        install -Dm644 "$icon" "$out/share/icons/hicolor/''${size}x''${size}/apps/openwebstart.png"
      fi
    done
    mkdir -p $out/share/openwebstart/jvm-registration/bin
    ln -s ${lib.getBin jdk11}/bin/java $out/share/openwebstart/jvm-registration/bin/java
    runHook postInstall
  '';

  postFixup = ''
    # javaws: JNLP launcher (stage 1), mirrors the upstream `javaws` executable
    makeWrapper ${lib.getBin jdk11}/bin/java $out/bin/javaws \
      --add-flags "-cp $out/share/openwebstart/openwebstart.jar" \
      --add-flags "com.openwebstart.launcher.OpenWebStartLauncher"
    makeWrapper ${lib.getBin jdk11}/bin/java $out/bin/itw-settings \
      --add-flags "-cp $out/share/openwebstart/openwebstart.jar" \
      --add-flags "com.openwebstart.launcher.ControlPanelLauncher"

    ln -s itw-settings $out/bin/openwebstart
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "openwebstart";
      exec = "itw-settings";
      icon = "openwebstart";
      desktopName = "OpenWebStart";
      genericName = "Java Web Start Control Panel";
      comment = "Manage settings, JVMs and cached applications of the OpenWebStart JNLP client";
      categories = [
        "Settings"
        "System"
      ];
    })

    # hidden helper entry so that xdg can associate .jnlp files with javaws
    (makeDesktopItem {
      name = "javaws";
      exec = "javaws %u";
      icon = "openwebstart";
      desktopName = "OpenWebStart javaws";
      comment = "Launch a Java Web Start (JNLP) application";
      noDisplay = true;
      mimeTypes = [ "application/x-java-jnlp-file" ];
      categories = [ "Network" ];
    })
  ];

  passthru = {
    inherit icedtea-web;
    jdk = jdk11;
    jvmRegistrationSubpath = "share/openwebstart/jvm-registration";
    tests.javaws-help = runCommand "openwebstart-javaws-help-test" { } ''
      export HOME=$(mktemp -d)
      # IcedTea-Web derives its config directory from user.home, which is
      # not writable in the build sandbox
      export JAVA_TOOL_OPTIONS="-Duser.home=$HOME"
      ${finalAttrs.finalPackage}/bin/javaws -help | grep -q SYNOPSIS
      touch $out
    '';
  };

  meta = {
    description = "Open-source reimplementation of Java Web Start (JNLP)";
    longDescription = ''
      OpenWebStart is an open-source reimplementation of the deprecated Java
      Web Start / JNLP standard. It is based on the IcedTea-Web project and
      manages JVM versions for the applications it launches.

      This package builds the OpenWebStart shaded jar from source with Maven
      (including a source build of the IcedTea-Web core, which is not
      published to Maven Central) and runs it on OpenJDK 11, matching the
      JDK bundled by the official installers.

      OpenWebStart normally downloads JVM runtimes at runtime. Instead of
      that, set `ows.jvm.manager.customSearchLocation` to
      `<package>/share/openwebstart/jvm-registration` in the deployment
      properties (`/etc/.java/deployment/deployment.properties` or
      `~/.config/icedtea-web/deployment.properties`) to use the nixpkgs JDK.
    '';
    homepage = "https://openwebstart.com/";
    changelog = "https://github.com/karakun/OpenWebStart/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.WITH lib.licenses.gpl2Only lib.licenses.classpathException20;
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [ paepcke ];
    mainProgram = "javaws";
    sourceProvenance = with lib.sourceTypes; [
      fromSource
      binaryBytecode # maven dependencies
    ];
  };
})
