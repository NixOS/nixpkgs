{
  lib,
  stdenv,
  fetchFromGitHub,
  writeShellScript,
  nix-update,
  nixosTests,
  callPackage,
  gradle_9,
  makeWrapper,
  temurin-jre-bin-25,
  jdk25_headless,
  libarchive,
  libepubgen,
  ffmpeg-headless,
  kepubify,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "grimmory";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "3.5.1";
=======
<<<<<<< HEAD
  version = "3.5.1";
=======
  version = "3.6.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "3.6.0";
=======
  version = "3.5.1";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  src = fetchFromGitHub {
    owner = "grimmory-tools";
    repo = "grimmory";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-vyANDumLIeEPPwlj7gE9qnFvTc0snBUElZ7N8eyQBE4=";
  };

  patches = [
    # gradle.fetchDeps fetches jacoco 0.8.15 instead of 0.8.14
    ./patch-jacoco-version.patch
  ];

<<<<<<< HEAD
=======
=======
    hash = "sha256-Cx1R7JZjEwzAQ99Xf5WvcQXALwOtaYX/DRvC2Q/HbjI=";
  };

>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-Cx1R7JZjEwzAQ99Xf5WvcQXALwOtaYX/DRvC2Q/HbjI=";
  };

=======
    hash = "sha256-vyANDumLIeEPPwlj7gE9qnFvTc0snBUElZ7N8eyQBE4=";
  };

  patches = [
    # gradle.fetchDeps fetches jacoco 0.8.15 instead of 0.8.14
    ./patch-jacoco-version.patch
  ];

>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  sourceRoot = "${finalAttrs.src.name}/backend";

  frontend = callPackage ./frontend.nix {
    inherit (finalAttrs) src version;
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    gradle_9
    makeWrapper
    jdk25_headless
  ];

  buildInputs = [
    ffmpeg-headless
    kepubify
    libarchive
    libepubgen
  ];

  mitmCache = gradle_9.fetchDeps {
    # inherit (finalAttrs) pname;
    pkg = finalAttrs.finalPackage;
    data = ./deps.json;
  };

  __darwinAllowLocalNetworking = true;

  env.APP_VERSION = finalAttrs.version;
  env.APP_REVISION = "nix";

  gradleBuildTask = "bootJar";

  gradleFlags = [
    "-Dorg.gradle.java.home=${jdk25_headless.home}"
    "-Dfile.encoding=utf-8"
  ];

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  gradleUpdateScript = ''
    runHook preBuild
    runHook preGradleUpdate

    TARGETARCH=amd64 gradle nixDownloadDeps
    TARGETARCH=arm64 gradle nixDownloadDeps
    runHook postGradleUpdate
  '';

<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  preConfigure = ''
    cp -r ${finalAttrs.frontend} frontend-dist
    chmod -R u+w frontend-dist
    gradleFlagsArray+=("-PfrontendDistDir=$PWD/frontend-dist")
  '';

  installPhase = ''
    mkdir -p $out/{bin,share/grimmory}
    cp build/libs/backend-${finalAttrs.version}.jar $out/share/grimmory/grimmory.jar

    makeWrapper ${lib.getExe temurin-jre-bin-25} $out/bin/grimmory \
      --set APP_VERSION ${finalAttrs.env.APP_VERSION} \
      --set APP_REVISION ${finalAttrs.env.APP_REVISION} \
      --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath finalAttrs.buildInputs}" \
      --add-flags "-Djava.library.path=${lib.makeLibraryPath finalAttrs.buildInputs}" \
      --add-flags "--enable-native-access=ALL-UNNAMED --enable-preview -XX:-UseBASE64Intrinsics -jar $out/share/grimmory/grimmory.jar"
  '';

  passthru.updateScript = writeShellScript "update-grimmory" ''
    ${lib.getExe nix-update} grimmory --subpackage frontend
    $(nix-build -A grimmory.mitmCache.updateScript --no-out-link)
  '';

  passthru.tests = {
    inherit (nixosTests) grimmory;
  };

  meta = {
    description = "Grimmory is a self-hosted library for your ebooks, comics and audiobooks.";
    homepage = "https://grimmory.org";
    changelog = "https://github.com/grimmory-tools/grimmory/releases/tag/v${finalAttrs.version}";
    mainProgram = "grimmory";
    maintainers = [ lib.maintainers.kraftnix ];
    license = lib.licenses.agpl3Only;
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
    sourceProvenance = with lib.sourceTypes; [
      fromSource
      binaryBytecode # mitm cache
    ];
  };
})
