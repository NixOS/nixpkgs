{
  stdenv,
  lib,
  fetchFromGitHub,
  makeWrapper,
  gradle_9,
  openjdk25_headless,
  dbus,
  callPackage,
  versionCheckHook,
  signal-cli,
  writeShellApplication,
  curl,
  nix-update,
}:

let
  gradle = gradle_9;
  libsignal-jni = callPackage ./libsignal-jni.nix { jdk = openjdk25_headless; };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "signal-cli";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0.14.10";
=======
<<<<<<< HEAD
  version = "0.14.10";
=======
  version = "0.14.11";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0.14.11";
=======
  version = "0.14.10";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "AsamK";
    repo = "signal-cli";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-Lv/rbpfPEDPY3MtVawM/gTIraoj7iO3pUWLixuEH/0Q=";
=======
<<<<<<< HEAD
    hash = "sha256-Lv/rbpfPEDPY3MtVawM/gTIraoj7iO3pUWLixuEH/0Q=";
=======
    hash = "sha256-mvUWOxlmvMvMZnG6UByYr38pgKLDVJ5sbrWS7BpdsEY=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-mvUWOxlmvMvMZnG6UByYr38pgKLDVJ5sbrWS7BpdsEY=";
=======
    hash = "sha256-Lv/rbpfPEDPY3MtVawM/gTIraoj7iO3pUWLixuEH/0Q=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  nativeBuildInputs = [
    gradle
    makeWrapper
  ];

  buildInputs = lib.optionals stdenv.hostPlatform.isLinux [
    dbus
  ];

  mitmCache = gradle.fetchDeps {
    pkg = signal-cli;
    data = ./deps.json;
  };

  __darwinAllowLocalNetworking = true;

  # Prefer IPv4 to fix sandboxed Darwin builds.
  env = lib.optionalAttrs stdenv.hostPlatform.isDarwin {
    JAVA_TOOL_OPTIONS = "-Djava.net.preferIPv4Stack=true";
  };

  # Use the JDK for building
  gradleFlags = [
    "-Dfile.encoding=utf-8"
    "-Dorg.gradle.java.home=${openjdk25_headless}"
  ];

  gradleBuildTask = "installDist";

  preGradleUpdate = ''
    gradle assemble
  '';

  # Tests require network access and a running signal server
  doCheck = false;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/lib $out/bin

    cp build/install/signal-cli/lib/* $out/lib/
    cp ${libsignal-jni}/lib/* $out/lib/
  ''
  + lib.optionalString stdenv.hostPlatform.isLinux ''
    makeWrapper ${openjdk25_headless}/bin/java $out/bin/signal-cli \
      --set JAVA_HOME "${openjdk25_headless}" \
      --add-flags "--enable-native-access=ALL-UNNAMED" \
      --add-flags "-classpath '$out/lib/*'" \
      --add-flags "-Djava.library.path=$out/lib" \
      --add-flags "org.asamk.signal.Main"
  ''
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    makeWrapper ${openjdk25_headless}/bin/java $out/bin/signal-cli \
      --set JAVA_HOME "${openjdk25_headless}" \
      --add-flags "--enable-native-access=ALL-UNNAMED" \
      --add-flags "-classpath '$out/lib/*'" \
      --add-flags "-Djava.library.path=$out/lib" \
      --add-flags "org.asamk.signal.Main"
  ''
  + ''
    runHook postInstall
  '';

  doInstallCheck = true;

  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru = {
    updateScript = lib.getExe (writeShellApplication {
      name = "signal-cli-update";
      runtimeInputs = [
        curl
        nix-update
      ];
      text = ''
        nix-update signal-cli
        nix-update signal-cli.passthru.libsignal-jni --version "$(curl --silent --location https://github.com/AsamK/signal-cli/raw/v"$(nix-instantiate --raw --eval -A signal-cli.version)"/libsignal-version)"
      '';
    });
    libsignal-jni = libsignal-jni;
  };

  meta = {
    homepage = "https://github.com/AsamK/signal-cli";
    description = "Command-line and dbus interface for communicating with the Signal messaging service";
    mainProgram = "signal-cli";
    changelog = "https://github.com/AsamK/signal-cli/blob/v${finalAttrs.version}/CHANGELOG.md";
    sourceProvenance = with lib.sourceTypes; [
      fromSource
      binaryBytecode
    ];
    license = lib.licenses.gpl3;
    maintainers = [
      lib.maintainers.klea
      lib.maintainers.akosseres
    ];
    platforms = lib.platforms.unix;
  };
})
