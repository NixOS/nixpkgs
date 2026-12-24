{
  lib,
  stdenv,
  fetchFromGitHub,
  gradle_9,
  jdk21,
  makeWrapper,
  makeDesktopItem,
  copyDesktopItems,
  wrapGAppsHook3,
  gtk3,
  gsettings-desktop-schemas,
  mpv-unwrapped,
  glib,
  fontconfig,
  libGL,
}:

let
  # Disable MuJS in libmpv to avoid global js_{malloc,free,realloc,strdup}
  # symbol collisions with quickjs-jvm's bundled libquickjs.so.
  mpvNoJs = mpv-unwrapped.override { javascriptSupport = false; };

  runtimeLibs = [
    (lib.getLib mpvNoJs)
    glib
    fontconfig
    libGL
  ];
in
stdenv.mkDerivation (finalAttrs: {
  pname = "simpmusic";
  version = "2.9.0";
  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "maxrave-dev";
    repo = "SimpMusic";
    tag = "v${finalAttrs.version}";
    fetchSubmodules = true;
    hash = "sha256-qHTAlMDj8ozPAG9I5HTsFpH9skES7+arOv8csleEjHI=";
  };

  mitmCache = gradle_9.fetchDeps {
    inherit (finalAttrs) pname;
    data = ./deps.json;
  };

  nativeBuildInputs = [
    gradle_9
    jdk21
    makeWrapper
    copyDesktopItems
    wrapGAppsHook3
  ];

  buildInputs = [
    gtk3
    gsettings-desktop-schemas
  ];

  gradleFlags = [
    "-Dorg.gradle.java.home=${jdk21}"
    "-Dorg.gradle.java.installations.auto-download=false"
    "-Dorg.gradle.java.installations.paths=${jdk21}"
    "-PisFullBuild=false"
    "--no-configuration-cache"
  ];

  # Collect only desktop JVM JARs + runtime classpath (skips ProGuard, Conveyor, and jpackage)
  gradleBuildTask = ":desktopApp:copyRuntimeLibs";
  gradleUpdateTask = finalAttrs.gradleBuildTask;

  preConfigure = ''
    export HOME="$TMPDIR/home"
    export ANDROID_USER_HOME="$HOME/.android"
    mkdir -p "$ANDROID_USER_HOME"
  '';

  # Disable foojay JDK auto-downloader and add a collision-safe JAR collector task
  postPatch = ''
    rm -f gradle/gradle-daemon-jvm.properties
    substituteInPlace settings.gradle.kts \
      --replace-fail 'id("org.gradle.toolchains.foojay-resolver-convention") version "1.0.0"' ""

    cat >> desktopApp/build.gradle.kts <<'EOF'

    tasks.register("copyRuntimeLibs") {
        val jvmJar = tasks.named("jvmJar")
        val runtimeCp = configurations.named("jvmRuntimeClasspath")
        val outDir = layout.buildDirectory.dir("nix-libs")
        dependsOn(jvmJar)
        inputs.files(jvmJar, runtimeCp)
        outputs.dir(outDir)
        doLast {
            val dir = outDir.get().asFile
            dir.deleteRecursively()
            dir.mkdirs()
            val files =
                (jvmJar.get().outputs.files.files + runtimeCp.get().files)
                    .filter { it.isFile && it.extension == "jar" }
                    .distinct()
                    .sortedWith(compareBy({ it.name }, { it.length() }, { it.parent }))
            val counts = mutableMapOf<String, Int>()
            files.forEach { file ->
                val n = counts.getOrDefault(file.name, 0)
                counts[file.name] = n + 1
                val targetName = if (n == 0) file.name else n.toString() + "-" + file.name
                file.copyTo(dir.resolve(targetName), overwrite = true)
            }
        }
    }
    EOF
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/share/simpmusic/lib" "$out/bin"
    cp -r desktopApp/build/nix-libs/. "$out/share/simpmusic/lib/"

    install -Dm444 composeApp/icon/circle_app_icon.png "$out/share/pixmaps/simpmusic.png"

    makeWrapper "${jdk21}/bin/java" "$out/bin/simpmusic" \
      --set MALLOC_ARENA_MAX 2 \
      --set-default _JAVA_AWT_WM_NONREPARENTING 1 \
      --set CLASSPATH "$out/share/simpmusic/lib/*" \
      --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath runtimeLibs}" \
      --add-flags "-Xmx512m" \
      --add-flags "-XX:MinHeapFreeRatio=20" \
      --add-flags "-XX:MaxHeapFreeRatio=40" \
      --add-flags "-XX:G1PeriodicGCInterval=60000" \
      --add-flags "--add-opens=java.base/java.nio=ALL-UNNAMED" \
      --add-flags "--add-opens=java.desktop/sun.awt=ALL-UNNAMED" \
      --add-flags "--add-opens=java.desktop/java.awt.peer=ALL-UNNAMED" \
      --add-flags "--add-opens=java.desktop/sun.awt.X11=ALL-UNNAMED" \
      --add-flags "-Dmpv.bundled.path=${lib.getLib mpvNoJs}/lib" \
      --add-flags "com.maxrave.simpmusic.MainKt"

    runHook postInstall
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "simpmusic";
      desktopName = "SimpMusic";
      comment = "A FOSS YouTube Music client";
      exec = "simpmusic %u";
      icon = "simpmusic";
      startupWMClass = "SimpMusic";
      categories = [
        "AudioVideo"
        "Audio"
        "Player"
        "Music"
      ];
      mimeTypes = [ "x-scheme-handler/simpmusic" ];
    })
  ];

  meta = {
    description = "Cross-platform YouTube Music client";
    homepage = "https://github.com/maxrave-dev/SimpMusic";
    changelog = "https://github.com/maxrave-dev/SimpMusic/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl3Plus;
    sourceProvenance = with lib.sourceTypes; [
      fromSource
      binaryBytecode # mitmCache Maven JARs
    ];
    mainProgram = "simpmusic";
    platforms = [ "x86_64-linux" ];
  };
})
