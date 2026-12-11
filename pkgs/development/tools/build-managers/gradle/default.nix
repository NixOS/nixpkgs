{
  callPackage,
  stdenv,
  fetchFromGitHub,
  gradle-native-platform ? null,
  jdk11,
  jdk21,
  jdk25,
  nix-update-script,
}:

let
  wrapGradle =
    {
      lib,
      callPackage,
      mitm-cache,
      replaceVars,
      symlinkJoin,
      concatTextFile,
      makeSetupHook,
      gradle-unwrapped,
      runCommand,
      ...
    }@args:
    let
      gradle = gradle-unwrapped.override args;
    in
    symlinkJoin {
      pname = "gradle";
      inherit (gradle) version;

      paths = [
        (makeSetupHook
          {
            name = "gradle-setup-hook";
            meta.license = lib.licenses.mit;
          }
          (concatTextFile {
            name = "setup-hook.sh";
            files = [
              (mitm-cache.setupHook)
              (replaceVars ./setup-hook.sh {
                # jdk used for keytool
                inherit (gradle) jdk;
                init_script = "${./init-build.gradle}";
              })
            ];
          })
        )
        gradle
        mitm-cache
      ];

      passthru = {
        fetchDeps = callPackage ./fetch-deps.nix { inherit mitm-cache; };
        inherit (gradle) jdk;
        unwrapped = gradle;
        tests = {
          toolchains =
            let
              javaVersion = lib.getVersion jdk11;
              javaMajorVersion = lib.versions.major javaVersion;
            in
            runCommand "detects-toolchains-from-nix-env"
              {
                # Use JDKs that are not the default for any of the gradle versions
                nativeBuildInputs = [
                  (gradle.override {
                    javaToolchains = [
                      jdk11
                    ];
                  })
                ];
                src = ./tests/toolchains;
              }
              ''
                cp -a $src/* .
                substituteInPlace ./build.gradle --replace-fail '@JAVA_VERSION@' '${javaMajorVersion}'
                env GRADLE_USER_HOME=$TMPDIR/gradle GRADLE_OPTS=-Dorg.gradle.native.dir=$TMPDIR/native \
                  gradle run --no-daemon --quiet --console plain > $out
                actual="$(<$out)"
                if [[ "${javaVersion}" != "$actual"* ]]; then
                  echo "Error: Expected '${javaVersion}', to start with '$actual'" >&2
                  exit 1
                fi
              '';
        }
        // gradle.tests;
      };

      meta = gradle.meta // {
        # prefer normal gradle/mitm-cache over this wrapper, this wrapper only provides the setup hook
        # and passthru
        priority = (gradle.meta.priority or lib.meta.defaultPriority) + 1;
      };
    };

  # Creates a Gradle without calling the package.
  mkGradle' =
    {
      version,
      hash,

      # The default JDK/JRE that will be used for derived Gradle packages.
      # A current LTS version of a JDK is a good choice.
      defaultJava,

      extraNativePlatformJars ? null,

      # The platforms supported by this Gradle package.
      # Gradle Native-Platform ships some binaries that
      # are compatible only with specific platforms.
      # As of 2022-04 this affects platform compatibility
      # of multiple Gradle releases, so this is used as default.
      # See https://github.com/gradle/native-platform#supported-platforms
      platforms ? [
        "aarch64-darwin"
        "aarch64-linux"
        "i686-windows"
        "x86_64-cygwin"
        "x86_64-linux"
        "x86_64-windows"
      ]
      ++ (if extraNativePlatformJars != null then [ "riscv64-linux" ] else [ ]),

      # Extra attributes to be merged into the resulting derivation's
      # meta attribute.
      meta ? { },

      # Put the update script in passthru. Should only be on a single attrpath
      # so that nixpkgs-update doesn't create duplicate PRs.
      updateScriptMajorVersion ? null,
    }@genArgs:

    {
      lib,
      stdenv,
      fetchurl,
      callPackage,
      makeWrapper,
      unzip,
      coreutils,
      findutils,
      ncurses5,
      ncurses6,
      gnused,
      udev,
      testers,
      runCommand,
      writeText,
      autoPatchelfHook,
      buildPackages,
<<<<<<< HEAD
<<<<<<< HEAD
      cacert,
      zip,
=======
<<<<<<< HEAD
      cacert,
      zip,
=======
      google-api-java-client,
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
      google-api-java-client,
=======
      cacert,
      zip,
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

      # The JDK/JRE used for running Gradle.
      java ? defaultJava,

      # Additional JDK/JREs to be registered as toolchains.
      # See https://docs.gradle.org/current/userguide/toolchains.html
      javaToolchains ? [ ],

      # Ignored arguments from calling .override on the wrapper.
      ...
    }:
    stdenv.mkDerivation (finalAttrs: {
      pname = "gradle";
      inherit version;

      src = fetchurl {
        inherit hash;
        url = "https://services.gradle.org/distributions/gradle-${version}-bin.zip";
      };

      dontBuild = true;

      nativeBuildInputs = [
        makeWrapper
        unzip
<<<<<<< HEAD
<<<<<<< HEAD
        zip
=======
<<<<<<< HEAD
        zip
=======
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
        zip
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
      ]
      ++ lib.optionals stdenv.hostPlatform.isLinux [
        autoPatchelfHook
      ];

      buildInputs = [
        stdenv.cc.cc
        ncurses5
        ncurses6
      ];

      # We only need to patchelf some libs embedded in JARs.
      dontAutoPatchelf = true;

      # All the installed Gradle libraries and binaries go here. Note that the Gradle wrapper
      # will look for a lib directory above its own directory (which is presumed to be bin)
      # for loading the main Gradle jar.
      gradleLibexec = "${placeholder "out"}/libexec/gradle";

      installPhase =
        let
          # set toolchains via installations.path property in gradle.properties.
          # See https://docs.gradle.org/current/userguide/toolchains.html#sec:custom_loc
          toolchainPaths = "org.gradle.java.installations.paths=${lib.concatStringsSep "," javaToolchains}";
          jnaLibraryPath = lib.optionalString stdenv.hostPlatform.isLinux (lib.makeLibraryPath [ udev ]);
          jnaFlag = lib.optionalString stdenv.hostPlatform.isLinux ''--add-flags "-Djna.library.path=${jnaLibraryPath}"'';
        in
        ''
          # Install all the Gradle jars.
          mkdir -vp $gradleLibexec
          cp -av lib/ $gradleLibexec
          [ -f $gradleLibexec/lib/gradle-launcher-*.jar ] || { echo "No Gradle launcher jar found!" >&2 && exit 1; }

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
          # google-api-client (GCS repositories and build cache) trusts only its bundled google.p12.
          # Replace it with a store made from cacert. Nothing reads google.jks.
          for jar in $gradleLibexec/lib/plugins/google-api-client-*.jar; do
            unzip -l "$jar" com/google/api/client/googleapis/google.p12 >/dev/null
            work="$(mktemp -d)"
            pushd "$work"
            export JAVA_TOOL_OPTIONS="-Dkeystore.pkcs12.certProtectionAlgorithm=NONE -Dkeystore.pkcs12.macAlgorithm=NONE"
            ${buildPackages.jre-generate-cacerts} ${buildPackages.jdk}/bin/keytool ${cacert}/etc/ssl/certs/ca-bundle.crt
            mkdir -p com/google/api/client/googleapis
            ${buildPackages.jdk}/bin/keytool -importkeystore -noprompt \
              -srckeystore cacerts -srcstorepass changeit \
              -destkeystore com/google/api/client/googleapis/google.p12 \
              -deststoretype PKCS12 -deststorepass notasecret
            unset JAVA_TOOL_OPTIONS
            touch -d @315619200 com/google/api/client/googleapis/google.p12
            zip -q -d "$jar" com/google/api/client/googleapis/google.jks
            zip -q -X "$jar" com/google/api/client/googleapis/google.p12
            popd
            rm -r "$work"
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
          # google-api-client (GCS repositories and build cache) trusts only
          # the trust store bundled in its jar. Replace the distribution's jar
          # with a build of the client library whose store is generated from
          # cacert, see pkgs/by-name/go/google-api-java-client.
          for jar in $gradleLibexec/lib/plugins/google-api-client-*.jar; do
            ourJar="google-api-client-${google-api-java-client.version}.jar"
            if [ "$(basename "$jar")" != "$ourJar" ]; then
              echo "Gradle bundles $(basename "$jar"), expected $ourJar." >&2
              echo "Update pkgs/by-name/go/google-api-java-client to the version Gradle bundles." >&2
              exit 1
            fi
            cp -v ${google-api-java-client}/share/java/"$ourJar" "$jar"
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
          # google-api-client (GCS repositories and build cache) trusts only its bundled google.p12.
          # Replace it with a store made from cacert. Nothing reads google.jks.
          for jar in $gradleLibexec/lib/plugins/google-api-client-*.jar; do
            unzip -l "$jar" com/google/api/client/googleapis/google.p12 >/dev/null
            work="$(mktemp -d)"
            pushd "$work"
            export JAVA_TOOL_OPTIONS="-Dkeystore.pkcs12.certProtectionAlgorithm=NONE -Dkeystore.pkcs12.macAlgorithm=NONE"
            ${buildPackages.jre-generate-cacerts} ${buildPackages.jdk}/bin/keytool ${cacert}/etc/ssl/certs/ca-bundle.crt
            mkdir -p com/google/api/client/googleapis
            ${buildPackages.jdk}/bin/keytool -importkeystore -noprompt \
              -srckeystore cacerts -srcstorepass changeit \
              -destkeystore com/google/api/client/googleapis/google.p12 \
              -deststoretype PKCS12 -deststorepass notasecret
            unset JAVA_TOOL_OPTIONS
            touch -d @315619200 com/google/api/client/googleapis/google.p12
            zip -q -d "$jar" com/google/api/client/googleapis/google.jks
            zip -q -X "$jar" com/google/api/client/googleapis/google.p12
            popd
            rm -r "$work"
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
          done

          # Set up toolchain paths in the gradle.properties.
          echo ${lib.escapeShellArg toolchainPaths} > $gradleLibexec/gradle.properties

          # Just use the existing gradle wrapper (usually called `gradlew`) as the main program.
          mkdir -vp $gradleLibexec/bin
          cp -v bin/gradle $gradleLibexec/bin/gradlew
          chmod +x $gradleLibexec/bin/gradlew
          patchShebangs --host $gradleLibexec/bin/gradlew

          # Ensure that JAVA_HOME is set so the installed Gradle wrapper picks it up.
          # The wrapper also needs coreutils, xargs, and sed.
          mkdir -vp $out/bin
          makeWrapper $gradleLibexec/bin/gradlew $out/bin/gradle \
            --set-default JAVA_HOME ${java} \
            --suffix PATH : ${
              lib.makeBinPath [
                coreutils
                findutils
                gnused
              ]
            } \
            ${jnaFlag}
        '';

      dontFixup = !stdenv.hostPlatform.isLinux;

      fixupPhase =
        let
          arch = if stdenv.hostPlatform.is64bit then "amd64" else "i386";
          newFileEvents = toString (lib.versionAtLeast version "8.12");
        in
        ''
          # get the correct jar executable for cross
          export PATH="${buildPackages.jdk}/bin:$PATH"
          . ${./patching.sh}

          nativeVersion="$(extractVersion native-platform $gradleLibexec/lib/native-platform-*.jar)"${
            lib.optionalString (extraNativePlatformJars != null) ''

              cp -t "$gradleLibexec/lib/" ${extraNativePlatformJars}/lib/*.jar
            ''
          }
          for variant in "" "-ncurses5" "-ncurses6"; do
            autoPatchelfInJar \
              $gradleLibexec/lib/native-platform-linux-${arch}$variant-''${nativeVersion}.jar \
              "${lib.getLib stdenv.cc.cc}/lib64:${
                lib.makeLibraryPath [
                  stdenv.cc.cc
                  ncurses5
                  ncurses6
                ]
              }"
          done

          # The file-events library _seems_ to follow the native-platform version, but
          # we won’t assume that.
          if [ -n "${newFileEvents}" ]; then
            fileEventsVersion="$(extractVersion gradle-fileevents $gradleLibexec/lib/gradle-fileevents-*.jar)"
            autoPatchelfInJar \
              $gradleLibexec/lib/gradle-fileevents-''${fileEventsVersion}.jar \
              "${lib.getLib stdenv.cc.cc}/lib64:${lib.makeLibraryPath [ stdenv.cc.cc ]}"
          else
            fileEventsVersion="$(extractVersion file-events $gradleLibexec/lib/file-events-*.jar)"
            autoPatchelfInJar \
              $gradleLibexec/lib/file-events-linux-${arch}-''${fileEventsVersion}.jar \
              "${lib.getLib stdenv.cc.cc}/lib64:${lib.makeLibraryPath [ stdenv.cc.cc ]}"
          fi

          # The scanner doesn't pick up the runtime dependency in the jar.
          # Manually add a reference where it will be found.
          mkdir $out/nix-support
          echo ${stdenv.cc.cc} > $out/nix-support/manual-runtime-dependencies
          # Gradle will refuse to start without _both_ 5 and 6 versions of ncurses.
          echo ${ncurses5} >> $out/nix-support/manual-runtime-dependencies
          echo ${ncurses6} >> $out/nix-support/manual-runtime-dependencies
          ${lib.optionalString stdenv.hostPlatform.isLinux "echo ${udev} >> $out/nix-support/manual-runtime-dependencies"}
        '';

      passthru.tests = {
        version = testers.testVersion {
          package = finalAttrs.finalPackage;
          command = ''
            env GRADLE_USER_HOME=$TMPDIR/gradle GRADLE_OPTS=-Dorg.gradle.native.dir=$TMPDIR/native \
              gradle --version
          '';
        };

        java-application = testers.testEqualContents {
          assertion = "can build and run a trivial Java application";
          expected = writeText "expected" "hello\n";
          actual =
            runCommand "actual"
              {
                nativeBuildInputs = [ finalAttrs.finalPackage ];
                src = ./tests/java-application;
              }
              ''
                cp -a $src/* .

                # Make sure GRADLE_OPTS works.
                env \
                  GRADLE_USER_HOME=$TMPDIR/gradle \
                  GRADLE_OPTS="-Dorg.gradle.native.dir=$TMPDIR/native -Dnix.test.mainClass=Main" \
                  gradle run --no-daemon --quiet --console plain > $out
              '';
        };
      };
      passthru.jdk = java;
      passthru.wrapped = callPackage wrapGradle {
        gradle-unwrapped = mkGradle genArgs;
      };
      passthru.updateScript =
        if updateScriptMajorVersion != null then
          nix-update-script {
            extraArgs = [
              "--url=https://github.com/gradle/gradle"
              "--use-github-releases"
              # Gradle’s .0 releases are tagged as `vX.Y.0`, but the actual
              # release version omits the `.0`, so we’ll want to only capture
              # the version up to but not including the trailing `.0`.
              "--version-regex=^v(${updateScriptMajorVersion}\\.\\d+(?:\\.[1-9]\\d?)?)(\\.0)?$"
            ];
          }
        else
          null;

      meta =

        {
          inherit platforms;
          description = "Enterprise-grade build system";
          longDescription = ''
            Gradle is a build system which offers you ease, power and freedom.
            You can choose the balance for yourself. It has powerful multi-project
            build support. It has a layer on top of Ivy that provides a
            build-by-convention integration for Ivy. It gives you always the choice
            between the flexibility of Ant and the convenience of a
            build-by-convention behavior.
          '';
          homepage = "https://www.gradle.org/";
          changelog = "https://docs.gradle.org/${version}/release-notes.html";
          downloadPage = "https://gradle.org/next-steps/?version=${version}";
          sourceProvenance = with lib.sourceTypes; [
            binaryBytecode
            binaryNativeCode
          ];
          license = lib.licenses.asl20;
          maintainers = with lib.maintainers; [
            britter
            liff
            lorenzleutgeb
          ];
          teams = [ lib.teams.java ];
          mainProgram = "gradle";
        }
        // meta;
    });

  # Calls the generated Gradle package with default arguments.
  mkGradle = args: callPackage (mkGradle' args) { };

  # gradle 9 ships native-platform 0.22-milestone-29
  # TODO: make this unconditional for all platforms
  gradle-native-platform-m29 = gradle-native-platform.overrideAttrs (
    finalAttrs: _: {
      version = "0.22-milestone-29";
      src = fetchFromGitHub {
        owner = "gradle";
        repo = "native-platform";
        tag = finalAttrs.version;
        hash = "sha256-HNVA6QDiPPKh0BQpCBjwiv4LNYxDySlqXcZjYC+FdFo=";
      };
      nativeVersionHash = "660c5614fbf4a5f2a75b1949f50a0caf5cd603558e7d8a26e50b933a0cfb79d1";
    }
  );
in
rec {
  # Keep these exposed (but not at toplevel) so users can call
  # `gradle-packages.mkGradle` as we do below,
  # and still have wrapGradle available if necessary.
  inherit mkGradle wrapGradle;

  # NOTE: Default JDKs that are hardcoded below must be LTS versions
  # and respect the compatibility matrix at
  # https://docs.gradle.org/current/userguide/compatibility.html

  gradle_9 = mkGradle {
<<<<<<< HEAD
<<<<<<< HEAD
    version = "9.9.3";
    hash = "sha256-TyE1t0HycqzIjBaKUiAqCmP87uDNYe51PaeWlM0rHks=";
=======
<<<<<<< HEAD
    version = "9.9.3";
    hash = "sha256-TyE1t0HycqzIjBaKUiAqCmP87uDNYe51PaeWlM0rHks=";
=======
    version = "9.9.4";
    hash = "sha256-sulIhJiiSV0S9JnVXJoW/Eixlh7wUdOE4TJ24zPen5s=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    version = "9.9.4";
    hash = "sha256-sulIhJiiSV0S9JnVXJoW/Eixlh7wUdOE4TJ24zPen5s=";
=======
    version = "9.9.3";
    hash = "sha256-TyE1t0HycqzIjBaKUiAqCmP87uDNYe51PaeWlM0rHks=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    defaultJava = jdk25;
    updateScriptMajorVersion = "9";
    extraNativePlatformJars =
      if stdenv.hostPlatform.isRiscV64 then gradle-native-platform-m29 else null;
  };
  gradle_8 = mkGradle {
<<<<<<< HEAD
<<<<<<< HEAD
    version = "8.14.8";
    hash = "sha256-lNqJaS/Dym0tDOa7SFSHYuoPGJe6REKG9cfzdZx69lE=";
=======
<<<<<<< HEAD
    version = "8.14.8";
    hash = "sha256-lNqJaS/Dym0tDOa7SFSHYuoPGJe6REKG9cfzdZx69lE=";
=======
    version = "8.14.9";
    hash = "sha256-p0sNYZ7l4A9mBSggnADWU7F2/yvdmPRJVzxYF8dMuP8=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    version = "8.14.9";
    hash = "sha256-p0sNYZ7l4A9mBSggnADWU7F2/yvdmPRJVzxYF8dMuP8=";
=======
    version = "8.14.8";
    hash = "sha256-lNqJaS/Dym0tDOa7SFSHYuoPGJe6REKG9cfzdZx69lE=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    defaultJava = jdk21;
    updateScriptMajorVersion = "8";
    extraNativePlatformJars = if stdenv.hostPlatform.isRiscV64 then gradle-native-platform else null;
  };

  # Default version of Gradle in nixpkgs.
  gradle = gradle_8;
}
