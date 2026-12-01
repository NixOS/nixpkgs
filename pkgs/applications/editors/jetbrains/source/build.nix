{
  # keep-sorted start
  ant,
  callPackage,
  fetchFromGitHub,
  fetchurl,
  fetchzip,
  fsnotifier,
  glibc,
  jetbrains,
  jetbrains-libdbm,
  kotlin,
  lib,
  linkFarm,
  makeWrapper,
  maven,
  p7zip,
  python3,
  runCommand,
  rustPlatform,
  stdenvNoCC,
  # keep-sorted end
}:
{
  version,
  buildNumber,
  buildType,
  ideaHash,
  androidHash,
  jpsHash,
  restarterHash,
  mvnDeps,
  repositories,
  kotlin-jps-plugin,
}:
let
  kotlin' = kotlin.overrideAttrs (oldAttrs: {
    version = "2.4.21-RC";
    src = fetchurl {
      url = oldAttrs.src.url;
      hash = "sha256-K5oArxFiw6fW4AXBBjO/Nj2gUPF3nKecwGVYdkyNyz8=";
    };
  });

  jbr = jetbrains.jdk-no-jcef;

  ideaSrc = fetchFromGitHub {
    owner = "jetbrains";
    repo = "intellij-community";
    rev = "${buildType}/${buildNumber}";
    hash = ideaHash;
  };

  androidSrc = fetchFromGitHub {
    owner = "jetbrains";
    repo = "android";
    rev = "${buildType}/${buildNumber}";
    hash = androidHash;
  };

  src = runCommand "source" { } ''
    cp -r ${ideaSrc} $out
    chmod +w -R $out
    cp -r ${androidSrc} $out/android
  '';

  # Use the libdbm version in our src.
  libdbm = jetbrains-libdbm.overrideAttrs (finalAttrs: {
    inherit src version;
  });

  restarter = rustPlatform.buildRustPackage {
    pname = "restarter";
    version = buildNumber;
    inherit src;
    sourceRoot = "${src.name}/native/restarter";

    cargoHash = restarterHash;

    # Allow static linking
    buildInputs = [
      # keep-sorted start
      glibc
      glibc.static
      # keep-sorted end
    ];
  };

  jpsRepo = callPackage ./jps_repo.nix { inherit jpsHash src jbr; };

  jps-bootstrap = stdenvNoCC.mkDerivation {
    pname = "jps-bootstrap";
    version = buildNumber;
    inherit src;
    sourceRoot = "${src.name}/platform/jps-bootstrap";
    nativeBuildInputs = [
      # keep-sorted start
      ant
      jbr
      makeWrapper
      # keep-sorted end
    ];
    patches = [
      ../patches/kotlinc-path.patch
      ../patches/jps-bootstrap-no-runtime-download.patch
    ];
    postPatch = "sed -i 's|KOTLIN_PATH_HERE|${kotlin'}|' src/main/java/org/jetbrains/jpsBootstrap/KotlinCompiler.kt";
    buildPhase = ''
      runHook preBuild

      BUILD_HOME=$(mktemp -d)
      ant -Duser.home=${jpsRepo} -Dbuild.dir="$BUILD_HOME" -f jps-bootstrap-classpath.xml

      runHook postBuild
    '';
    installPhase = ''
      runHook preInstall

      mkdir -p $out/share/java/
      cp "$BUILD_HOME/jps-bootstrap.classes.jar" $out/share/java/jps-bootstrap.jar
      cp -r "$BUILD_HOME/jps-bootstrap.out.lib" $out/share/java/jps-bootstrap-classpath
      makeWrapper ${jbr}/bin/java $out/bin/jps-bootstrap \
        --add-flags "${javaOpens}" \
        --add-flags "-cp $out/share/java/jps-bootstrap-classpath/'*' org.jetbrains.jpsBootstrap.JpsBootstrapMain"

      runHook postInstall
    '';
  };

  javaOpens = "--add-opens=java.base/sun.nio.ch=ALL-UNNAMED --add-opens=java.base/jdk.internal.ref=ALL-UNNAMED";

  fleetCompilerPlugin =
    {
      name,
      kotlincFlags,
    }:
    stdenvNoCC.mkDerivation {
      pname = "fleet-${name}-compiler-plugin";
      version = buildNumber;
      inherit src;
      sourceRoot = "${src.name}/fleet/compiler-plugins/${name}";
      nativeBuildInputs = [
        jbr
        kotlin'
      ];
      buildPhase = ''
        runHook preBuild

        kotlinc ${kotlincFlags} -jvm-target 21 \
          -cp ${kotlin'}/lib/kotlin-compiler.jar:${kotlin'}/lib/annotations-13.0.jar \
          -d classes srcJvmMain
        cp -r resources/META-INF/services classes/META-INF/

        runHook postBuild
      '';
      installPhase = ''
        runHook preInstall

        mkdir -p $out/lib
        jar cf $out/lib/${name}-compiler-plugin.jar -C classes .

        runHook postInstall
      '';
    };

  rpcCompilerPlugin = fleetCompilerPlugin {
    name = "rpc";
    kotlincFlags = "-Xcontext-parameters";
  };

  expectsCompilerPlugin = fleetCompilerPlugin {
    name = "expects";
    kotlincFlags = "-opt-in=org.jetbrains.kotlin.config.MessageCollectorAccess";
  };

  jcefUrl = "https://cache-redirector.jetbrains.com/intellij-jbr/jcef-linux-x64-263-b16.tar.gz";

  libwebp = fetchurl {
    url = "https://cache-redirector.jetbrains.com/intellij-dependencies/org/jetbrains/intellij/deps/libwebp/1.6.0/libwebp-1.6.0.tar.gz";
    hash = "sha256-Sl2P7EY4rgelbo0AkphlDQfNBsXd29Bt6Dwo1cYvaKU=";
  };

  libghostty-vt = fetchurl {
    url = "https://cache-redirector.jetbrains.com/files/p/ij/intellij-build-dependencies/libghostty-vt/libghostty-vt-0.1.0-tip+3a3047f6b.8.zip.zst";
    hash = "sha256-a1HgeiFLEU+HJMSrDt4uMaqJ8DdyOKt2ouJQZLvh2jk=";
  };

  preloadedDownloads = runCommand "intellij-preloaded-downloads" { } ''
    mkdir -p $out/jcef
    tar -czf $out/jcef.tar.gz -C $out jcef
    rmdir $out/jcef
    ln -s ${libwebp} $out/libwebp.tar.gz
    ln -s ${libghostty-vt} $out/libghostty-vt.zip.zst
    {
      printf 'intellij-build-downloads\t1\n'
      for entry in \
        "jcef.tar.gz ${jcefUrl}" \
        "libwebp.tar.gz ${lib.head libwebp.urls}" \
        "libghostty-vt.zip.zst ${lib.head libghostty-vt.urls}"; do
        set -- $entry
        printf '%s\t%s\t%s\n' "$1" "$(sha256sum "$out/$1" | cut -d' ' -f1)" "$2"
      done
    } > $out/manifest.tsv
  '';

  artefactsJson = lib.importJSON mvnDeps;
  mkRepoEntry = entry: {
    name = ".m2/repository/" + entry.path;
    path = fetchurl {
      urls = lib.concatMap (url: [
        "https://cache-redirector.jetbrains.com/${url}/${entry.url}"
        "https://${url}/${entry.url}"
      ]) repositories;
      # Do not try to retry 4xx errors
      curlOptsList = [ "--no-retry-all-errors" ];
      sha256 = entry.hash;
    };
  };
  mvnRepo = linkFarm "intellij-deps" (map mkRepoEntry artefactsJson);

  kotlin-jps-plugin-classpath =
    let
      repoBaseUrl = "packages.jetbrains.team/maven/p/ij/intellij-dependencies";
      repoUrls = [
        "https://cache-redirector.jetbrains.com/${repoBaseUrl}"
        "https://${repoBaseUrl}"
      ];
      groupId = "org/jetbrains/kotlin";
      artefactId = "kotlin-jps-plugin-classpath";
      version = kotlin-jps-plugin.version;
    in
    fetchurl {
      urls = map (
        url:
        lib.concatStringsSep "/" [
          url
          groupId
          artefactId
          version
          "${artefactId}-${version}.jar"
        ]
      ) repoUrls;
      hash = kotlin-jps-plugin.hash;
    };

  targetClass =
    if buildType == "pycharm" then
      "intellij.pycharm.community.build"
    else
      "intellij.idea.community.build";
  targetName =
    if buildType == "pycharm" then
      "PyCharmCommunityInstallersBuildTarget"
    else
      "OpenSourceCommunityInstallersBuildTarget";

  xplat-launcher = fetchzip {
    urls = [
      "https://cache-redirector.jetbrains.com/intellij-dependencies/org/jetbrains/intellij/deps/launcher/242.22926/launcher-242.22926.tar.gz"
      "https://packages.jetbrains.team/maven/p/ij/intellij-dependencies/org/jetbrains/intellij/deps/launcher/242.22926/launcher-242.22926.tar.gz"
    ];
    hash = "sha256-ttrQZUbBvvyH1BSVt1yWOoD82WwRi/hkoRfrsdCjwTA=";
    stripRoot = false;
  };

in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "${buildType}-oss";
  inherit version buildNumber;
  name = "${finalAttrs.pname}-${version}.tar.gz";
  inherit src;
  nativeBuildInputs = [
    # keep-sorted start
    jbr
    jps-bootstrap
    p7zip
    python3
    # keep-sorted end
  ];
  repo = mvnRepo;

  patches = [
    ../patches/no-download.patch
    ../patches/disable-sbom-generation.patch
    ../patches/bump-jackson-core-in-source.patch
    ../patches/restore-jps-compilation.patch
    ../patches/move-secondary-java-classes.patch
  ];

  # Regarding brokenPlugins.json:
  #  We provide an empty brokenPlugins.json because the original file is 2.8 MB in size and can't be reliably
  #  downloaded without hash changes. The file is not important for the IDEs to function properly.
  postPatch = ''
    cp ${restarter}/bin/restarter bin/linux/amd64/restarter
    cp ${fsnotifier}/bin/fsnotifier bin/linux/amd64/fsnotifier
    cp ${libdbm}/lib/libdbm.so bin/linux/amd64/libdbm.so

    substituteInPlace \
      platform/build-scripts/src/org/jetbrains/intellij/build/kotlin/KotlinCompilerDependencyDownloader.kt \
      --replace-fail 'JPS_PLUGIN_CLASSPATH_HERE' '${kotlin-jps-plugin-classpath}' \
      --replace-fail 'KOTLIN_PATH_HERE' '${kotlin'}'
    substituteInPlace \
      platform/build-scripts/downloader/src/org/jetbrains/intellij/build/dependencies/JdkDownloader.kt \
      --replace-fail 'JDK_PATH_HERE' '${jbr}/lib/openjdk'
    substituteInPlace \
      platform/build-scripts/src/org/jetbrains/intellij/build/impl/brokenPlugins.kt \
      --replace-fail 'BROKEN_PLUGINS_HERE' '${./brokenPlugins.json}'
    substituteInPlace \
      platform/build-scripts/src/org/jetbrains/intellij/build/impl/LinuxDistributionBuilder.kt \
      --replace-fail 'XPLAT_LAUNCHER_PREBUILT_PATH_HERE' '${xplat-launcher}'
    substituteInPlace \
      build/deps/src/org/jetbrains/intellij/build/impl/BundledMavenDownloader.kt \
      --replace-fail 'MAVEN_REPO_HERE' '${mvnRepo}/.m2/repository/' \
      --replace-fail 'MAVEN_PATH_HERE' '${maven}/maven'

    python3 ${./fix-jps-model.py} . \
      ${rpcCompilerPlugin}/lib/rpc-compiler-plugin.jar \
      ${expectsCompilerPlugin}/lib/expects-compiler-plugin.jar

    echo '${buildNumber}.SNAPSHOT' > build.txt
  '';

  configurePhase = ''
    runHook preConfigure

    ln -s "$repo"/.m2 ../.m2
    export JPS_BOOTSTRAP_COMMUNITY_HOME="$PWD"
    jps-bootstrap \
      -Dbuild.number=${buildNumber} \
      -Djps.kotlin.home=${kotlin'} \
      -Dintellij.build.target.os=linux \
      -Dintellij.build.target.arch=x64 \
      -Dintellij.build.skip.build.steps=mac_artifacts,mac_dmg,mac_sit,windows_exe_installer,windows_sign,repair_utility_bundle_step,sources_archive \
      -Dintellij.build.unix.snaps=false \
      -Dintellij.build.download.preloaded.manifest=${preloadedDownloads}/manifest.tsv \
      --java-argfile-target=java_argfile \
      "$PWD" \
      ${targetClass} \
      ${targetName}

    runHook postConfigure
  '';
  buildPhase = ''
    runHook preBuild

    java \
      ${javaOpens} \
      -Djps.kotlin.home=${kotlin'} \
      "@java_argfile"

    runHook postBuild
  '';
  installPhase = ''
    runHook preInstall
    mv out/*/artifacts/*-no-jbr.tar.gz $out
    runHook postInstall
  '';

  passthru = {
    inherit
      version
      buildNumber
      # this is jetbrains-libdbm but using the sources from the IDE build.
      libdbm
      jps-bootstrap
      ;
  };
})
