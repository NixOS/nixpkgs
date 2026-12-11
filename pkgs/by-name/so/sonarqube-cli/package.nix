{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  makeBinaryWrapper,
  glib,
  libsecret,
}:

let
  libPath = lib.makeLibraryPath [
    libsecret
    glib
  ];
in
stdenv.mkDerivation (finalAttrs: {
  __structuredAttrs = true;

  pname = "sonarqube-cli";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1.13.1.18209";
=======
<<<<<<< HEAD
  version = "1.13.1.18209";
=======
  version = "1.14.0.18819";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.14.0.18819";
=======
  version = "1.13.1.18209";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src =
    let
      baseUrl = "https://binaries.sonarsource.com/Distribution/sonarqube-cli/${finalAttrs.version}";
    in
    {
      x86_64-linux = fetchurl {
        url = "${baseUrl}/linux/sonarqube-cli-${finalAttrs.version}-linux-x86-64.bin";
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
        hash = "sha256-suP6z2A4UUyEb3w8+it88KB2HIsFL8W3b+QkzfvJybc=";
      };
      aarch64-linux = fetchurl {
        url = "${baseUrl}/linux/sonarqube-cli-${finalAttrs.version}-linux-arm64.bin";
        hash = "sha256-zgGMjdps7xY0FqrXQtgZLFh8c6Ub1AvpRB9IeA8k80M=";
      };
      aarch64-darwin = fetchurl {
        url = "${baseUrl}/macos/sonarqube-cli-${finalAttrs.version}-macos-arm64.bin";
        hash = "sha256-9d4H6YCnhKFsU1rlHigW31lh4uzbE2IkFYvgh/Y+qeI=";
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
        hash = "sha256-xTtttyryOGVUpnD09tz4S0Sn55fBa60WhL8lRF5kWM0=";
      };
      aarch64-linux = fetchurl {
        url = "${baseUrl}/linux/sonarqube-cli-${finalAttrs.version}-linux-arm64.bin";
        hash = "sha256-ORtTS3j9k1t5MHmt74dM5DC0TPf5R06txwyWcZYzGtA=";
      };
      aarch64-darwin = fetchurl {
        url = "${baseUrl}/macos/sonarqube-cli-${finalAttrs.version}-macos-arm64.bin";
        hash = "sha256-8AQlEkYG9rToJE1TbgcPC7zsHsNMTIZgx9KdHzwuYns=";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
        hash = "sha256-suP6z2A4UUyEb3w8+it88KB2HIsFL8W3b+QkzfvJybc=";
      };
      aarch64-linux = fetchurl {
        url = "${baseUrl}/linux/sonarqube-cli-${finalAttrs.version}-linux-arm64.bin";
        hash = "sha256-zgGMjdps7xY0FqrXQtgZLFh8c6Ub1AvpRB9IeA8k80M=";
      };
      aarch64-darwin = fetchurl {
        url = "${baseUrl}/macos/sonarqube-cli-${finalAttrs.version}-macos-arm64.bin";
        hash = "sha256-9d4H6YCnhKFsU1rlHigW31lh4uzbE2IkFYvgh/Y+qeI=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
      };
    }
    .${stdenv.hostPlatform.system} or (throw "Unsupported system: ${stdenv.hostPlatform.system}");

  strictDeps = true;

  nativeBuildInputs = lib.optionals stdenv.hostPlatform.isLinux [
    autoPatchelfHook
    makeBinaryWrapper
  ];

  buildInputs = lib.optionals stdenv.hostPlatform.isLinux [
    stdenv.cc.cc.lib
  ];

  dontUnpack = true;
  dontConfigure = true;
  dontBuild = true;

  # The distributed binary is a Bun standalone executable: the application is
  # appended to the runtime as trailing data that Bun locates from the end of
  # the file. Stripping rewrites the ELF and discards that payload, leaving the
  # bare Bun runtime, so stripping must be disabled.
  dontStrip = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 $src $out/bin/sonar
    runHook postInstall
  '';

  # The binary dlopen()s libsecret-1.so.0, libgobject-2.0.so.0 and
  # libglib-2.0.so.0 for keychain storage. Patching the ELF (RPATH/NEEDED)
  # corrupts the Bun payload, so expose them via LD_LIBRARY_PATH.
  postFixup = lib.optionalString stdenv.hostPlatform.isLinux ''
    wrapProgram $out/bin/sonar \
      --prefix LD_LIBRARY_PATH : ${libPath}
  '';

  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck
    export HOME=$(mktemp -d)
    $out/bin/sonar --help 2>&1 | grep -qF "SonarQube CLI"
    runHook postInstallCheck
  '';

  passthru.updateScript = ./update.sh;

  meta = {
    description = "Command-line companion for SonarQube Cloud and SonarQube Server";
    longDescription = ''
      The SonarQube CLI (sonar) is a command-line companion for SonarQube Cloud
      and SonarQube Server. It lets you scan for secrets, analyze local changes,
      query projects and issues, and wire SonarQube into AI coding assistants,
      all from your terminal.
    '';
    homepage = "https://www.sonarsource.com/sonarqube/cli";
    # The public source is LGPL-3.0-or-later, but the distributed binary bundles
    # proprietary commercial components (sonar-secrets, sca-scanner-cli), so the
    # artifact as a whole is unfree.
    license = lib.licenses.unfree;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    maintainers = with lib.maintainers; [
      kmjayadeep
      jayadeep-km-sonarsource
    ];
    mainProgram = "sonar";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
      "aarch64-darwin"
    ];
  };
})
