{
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
  desktopToDarwinBundle,
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  desktopToDarwinBundle,
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  fetchFromGitHub,
  gradle_8,
  jdk17_headless,
  jre,
  lib,
  makeWrapper,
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
<<<<<<< HEAD
<<<<<<< HEAD
  version = "3.4.42.0";
=======
<<<<<<< HEAD
  version = "3.4.42.0";
=======
  version = "3.4.43.1";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "3.4.43.1";
=======
  version = "3.4.42.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "ATLauncher";
    repo = "ATLauncher";
    rev = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-NqtGsQqyuCQC0UtdTsJ3JVMbpT6gW2iJgEX4G/6xrXs=";
=======
<<<<<<< HEAD
    hash = "sha256-NqtGsQqyuCQC0UtdTsJ3JVMbpT6gW2iJgEX4G/6xrXs=";
=======
    hash = "sha256-6XTPPGzCBfbpM7XOLCseW7c4P8V5Df9YQ6dvhNszXzo=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-6XTPPGzCBfbpM7XOLCseW7c4P8V5Df9YQ6dvhNszXzo=";
=======
    hash = "sha256-NqtGsQqyuCQC0UtdTsJ3JVMbpT6gW2iJgEX4G/6xrXs=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  patches = [
    # Launch4j does not publish the Linux workdir artifact selected on aarch64.
    # Nixpkgs only needs the cross-platform jar, so remove the Windows exe task.
    ./remove-launch4j.patch
<<<<<<< HEAD
<<<<<<< HEAD
  ];
=======
<<<<<<< HEAD
<<<<<<< HEAD
  ];
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  ]
  # the app bundle plugin looks up /usr/libexec/java_home when applied on macOS,
  # nixpkgs only builds the jar
  ++ lib.optionals stdenvNoCC.hostPlatform.isDarwin [ ./remove-macappbundle.patch ];
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  ];
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  nativeBuildInputs = [
    gradle
    makeWrapper
<<<<<<< HEAD
<<<<<<< HEAD
  ];
=======
<<<<<<< HEAD
  ];
=======
  ]
  ++ lib.optionals stdenvNoCC.hostPlatform.isDarwin [ desktopToDarwinBundle ];
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  ]
  ++ lib.optionals stdenvNoCC.hostPlatform.isDarwin [ desktopToDarwinBundle ];
=======
  ];
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  mitmCache = gradle.fetchDeps {
    inherit (finalAttrs) pname;
    data = ./deps.json;
  };

<<<<<<< HEAD
<<<<<<< HEAD
  doCheck = true;

  gradleBuildTask = "shadowJar";
=======
<<<<<<< HEAD
<<<<<<< HEAD
  doCheck = true;

  gradleBuildTask = "shadowJar";
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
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
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  doCheck = true;

  gradleBuildTask = "shadowJar";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  gradleFlags = [
    "-Dorg.gradle.java.home=${jdk17_headless.home}"
  ];

  installPhase =
    let
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
      runtimeLibraries = [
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
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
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
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
      runtimeLibraries = [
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
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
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
<<<<<<< HEAD
<<<<<<< HEAD
      install -D -m444 ${packagingDir}/atlauncher.png -t $out/share/icons/hicolor/128x128/apps
=======
<<<<<<< HEAD
<<<<<<< HEAD
      install -D -m444 ${packagingDir}/atlauncher.png -t $out/share/icons/hicolor/128x128/apps
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    ''
    # With a png, desktopToDarwinBundle skips the svg and makes only a 128x128 app icon
    + lib.optionalString stdenvNoCC.hostPlatform.isLinux ''
      install -D -m444 ${packagingDir}/atlauncher.png -t $out/share/icons/hicolor/128x128/apps
    ''
    + ''
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
      install -D -m444 ${packagingDir}/atlauncher.png -t $out/share/icons/hicolor/128x128/apps
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
      install -D -m444 ${packagingDir}/atlauncher.svg -t $out/share/icons/hicolor/scalable/apps
    '';

  meta = {
<<<<<<< HEAD
<<<<<<< HEAD
    broken = stdenvNoCC.hostPlatform.isDarwin; # https://github.com/NixOS/nixpkgs/issues/356259
=======
<<<<<<< HEAD
    broken = stdenvNoCC.hostPlatform.isDarwin; # https://github.com/NixOS/nixpkgs/issues/356259
=======
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    broken = stdenvNoCC.hostPlatform.isDarwin; # https://github.com/NixOS/nixpkgs/issues/356259
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    changelog = "https://github.com/ATLauncher/ATLauncher/blob/v${finalAttrs.version}/CHANGELOG.md";
    description = "Simple and easy to use Minecraft launcher which contains many different modpacks for you to choose from and play";
    downloadPage = "https://atlauncher.com/downloads";
    homepage = "https://atlauncher.com";
    license = lib.licenses.gpl3;
    mainProgram = "atlauncher";
<<<<<<< HEAD
<<<<<<< HEAD
    maintainers = with lib.maintainers; [ getpsyched ];
=======
<<<<<<< HEAD
<<<<<<< HEAD
    maintainers = with lib.maintainers; [ getpsyched ];
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    maintainers = with lib.maintainers; [
      getpsyched
      iedame
    ];
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    maintainers = with lib.maintainers; [ getpsyched ];
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    platforms = lib.platforms.all;
    sourceProvenance = with lib.sourceTypes; [
      fromSource
      binaryBytecode # mitm cache
    ];
  };
})
