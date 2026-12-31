{
  desktopToDarwinBundle,
  fetchFromGitHub,
  gradle_8,
  jdk17,
  jre,
  lib,
  makeWrapper,
  nix-update-script,
  stdenvNoCC,

  gamemodeSupport ? stdenvNoCC.hostPlatform.isLinux,
  textToSpeechSupport ? stdenvNoCC.hostPlatform.isLinux,
  additionalLibs ? [ ],

  # dependencies
  flite,
  gamemode,
  libglvnd,
  libpulseaudio,
  udev,
  libxxf86vm,
  libxcursor,
  libx11,
}:
let
  # "Deprecated Gradle features were used in this build, making it incompatible with Gradle 9.0."
  gradle = gradle_8;
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "atlauncher";
  version = "3.4.44.0";

  src = fetchFromGitHub {
    owner = "ATLauncher";
    repo = "ATLauncher";
    rev = "v${finalAttrs.version}";
    hash = "sha256-KVYeuQWN00t2HGmQSoHN+D7c6bmxja0qC8T8tqWQvUY=";
  };

  patches = [
    # Launch4j does not publish the Linux workdir artifact selected on aarch64.
    # Nixpkgs only needs the cross-platform jar, so remove the Windows exe task.
    ./remove-launch4j.patch
  ]
  # the app bundle plugin looks up /usr/libexec/java_home when applied on macOS,
  # nixpkgs only builds the jar
  ++ lib.optionals stdenvNoCC.hostPlatform.isDarwin [ ./remove-macappbundle.patch ];

  # this test measures text, but the darwin sandbox has no access to the system fonts
  postPatch = lib.optionalString stdenvNoCC.hostPlatform.isDarwin ''
    cat >> build.gradle << 'EOF'
    test {
        filter {
            excludeTestsMatching("com.atlauncher.gui.components.ConsoleTest.wrappedLinesStayInOrderAcrossWindowEdges")
        }
    }
    EOF
  '';

  nativeBuildInputs = [
    gradle
    makeWrapper
  ]
  ++ lib.optionals stdenvNoCC.hostPlatform.isDarwin [ desktopToDarwinBundle ];

  mitmCache = gradle.fetchDeps {
    inherit (finalAttrs) pname;
    data = ./deps.json;
  };

  # gradle's mitm-cache proxy and daemon listen on localhost
  __darwinAllowLocalNetworking = true;
  # Java's dual-stack sockets prevent Gradle from connecting to its daemon
  # inside the Darwin sandbox
  env = lib.optionalAttrs stdenvNoCC.hostPlatform.isDarwin {
    JAVA_TOOL_OPTIONS = "-Djava.net.preferIPv4Stack=true";
  };

  doCheck = true;

  gradleBuildTask = "shadowJar";
  # nixDownloadDeps can't resolve the nekodetector jar, which is built locally
  gradleUpdateTask = "${finalAttrs.gradleBuildTask} test";

  gradleFlags = [
    "-Dorg.gradle.java.home=${jdk17.home}"
  ];

  installPhase =
    let
      runtimeLibraries =
        lib.optionals stdenvNoCC.hostPlatform.isLinux [
          libglvnd
          libpulseaudio
          udev
          libx11
          libxcursor
          libxxf86vm
        ]
        ++ lib.optional gamemodeSupport gamemode.lib
        ++ lib.optional textToSpeechSupport flite
        ++ additionalLibs;
    in
    ''
      runHook preInstall

      mkdir -p $out/{bin,share/java}
      cp build/libs/ATLauncher-${finalAttrs.version}.jar $out/share/java/ATLauncher.jar

      makeWrapper ${lib.getExe jre} $out/bin/atlauncher \
        --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath runtimeLibraries}" \
        --add-flags "-jar $out/share/java/ATLauncher.jar" \
        --add-flags "--working-dir \"\''${XDG_DATA_HOME:-\$HOME/.local/share}/ATLauncher\"" \
        --add-flags "--no-launcher-update"

      runHook postInstall
    '';

  postInstall =
    let
      packagingDir = "${finalAttrs.src}/packaging/linux/_common";
    in
    ''
      install -D -m444 ${packagingDir}/atlauncher.desktop -t $out/share/applications
      install -D -m444 ${packagingDir}/atlauncher.metainfo.xml -t $out/share/metainfo
    ''
    # With a png, desktopToDarwinBundle skips the svg and makes only a 128x128 app icon
    + lib.optionalString stdenvNoCC.hostPlatform.isLinux ''
      install -D -m444 ${packagingDir}/atlauncher.png -t $out/share/icons/hicolor/128x128/apps
    ''
    + ''
      install -D -m444 ${packagingDir}/atlauncher.svg -t $out/share/icons/hicolor/scalable/apps
    '';

  passthru.updateScript = nix-update-script { };

  meta = {
    changelog = "https://github.com/ATLauncher/ATLauncher/blob/v${finalAttrs.version}/CHANGELOG.md";
    description = "Simple and easy to use Minecraft launcher which contains many different modpacks for you to choose from and play";
    downloadPage = "https://atlauncher.com/downloads";
    homepage = "https://atlauncher.com";
    license = lib.licenses.gpl3;
    mainProgram = "atlauncher";
    maintainers = with lib.maintainers; [
      getpsyched
      iedame
    ];
    platforms = lib.platforms.all;
    sourceProvenance = with lib.sourceTypes; [
      fromSource
      binaryBytecode # mitm cache
    ];
  };
})
