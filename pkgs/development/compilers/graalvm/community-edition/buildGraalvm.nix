{
  lib,
  stdenv,
  alsa-lib,
  autoPatchelfHook,
  cacert,
  cairo,
  cups,
  fontconfig,
  glib,
  glibc,
  gtk3,
  jre-generate-cacerts,
  makeWrapper,
  musl,
  runCommandCC,
  setJavaClassPath,
  unzip,
  libxtst,
  libxrender,
  libxi,
  libxext,
  libx11,
  zlib,
  # extra params
  extraCLibs ? [ ],
  gtkSupport ? stdenv.hostPlatform.isLinux,
  useMusl ? false,
  ...
}@args:

let
  extraArgs = removeAttrs args [
    "lib"
    "stdenv"
    "alsa-lib"
    "autoPatchelfHook"
    "cacert"
    "cairo"
    "cups"
    "darwin"
    "darwinMinVersionHook"
    "fontconfig"
    "glib"
    "glibc"
    "gtk3"
    "jre-generate-cacerts"
    "makeWrapper"
    "musl"
    "runCommandCC"
    "setJavaClassPath"
    "unzip"
    "libxtst"
    "libxrender"
    "libxi"
    "libxext"
    "libx11"
    "zlib"
    "extraCLibs"
    "gtkSupport"
    "useMusl"
    "passthru"
    "meta"
  ];

  cLibs = lib.optionals stdenv.hostPlatform.isLinux (
    [
      glibc
      zlib.static
    ]
    ++ lib.optionals (!useMusl) [ glibc.static ]
    ++ lib.optionals useMusl [ musl ]
    ++ extraCLibs
  );

  # GraalVM 25.6+ requires a `.symbols` manifest next to every static library
  # found on `-H:CLibraryPath`. Recreate each library directory with the same
  # contents plus generated manifests, since e.g. glibc.static and zlib.static
  # don't ship them.
  nativeImageCLibs = runCommandCC "graalvm-native-image-clibs" { } ''
    i=0
    for libdir in ${lib.escapeShellArgs (map (pkg: "${pkg}/lib") cLibs)}; do
      outdir=$out/$i
      mkdir -p "$outdir"
      for file in "$libdir"/*; do
        [ -e "$file" ] || continue
        ln -sf "$file" "$outdir/$(basename "$file")"
      done
      for lib in "$outdir"/*.a; do
        [ -e "$lib" ] || continue
        # Preserve a manifest shipped by the package, if there is one.
        if [ -e "$lib.symbols" ]; then
          continue
        fi
        # Only JNI entry points need to be listed. GraalVM treats static
        # libraries without any such symbols as non-JNI libraries.
        nm -g "$lib" 2>/dev/null \
          | awk -v darwin=${if stdenv.hostPlatform.isDarwin then "1" else "0"} '
              NF >= 3 && ($2 == "T" || $2 == "W") {
                name = $3
                if (darwin) sub(/^_/, "", name)
                if (name ~ /^(JNI_OnLoad_|JNI_OnUnload_|Java_)/) print name
              }' \
          | LC_ALL=C sort -u > "$lib.symbols" || true
      done
      i=$((i + 1))
    done
  '';

  # GraalVM 21.3.0+ expects musl-gcc as <system>-musl-gcc.
  # Wrapper (not symlink) because GCC >= 16 implicitly links -latomic_asneeded,
  # which is not on musl-gcc's library search path.
  musl-gcc = (
    runCommandCC "musl-gcc" { } ''
      mkdir -p $out/bin
      cat > $out/bin/${stdenv.hostPlatform.system}-musl-gcc <<EOF
        #!/bin/sh
        exec ${lib.getDev musl}/bin/musl-gcc -fno-link-libatomic "\$@"
      EOF
      chmod +x $out/bin/${stdenv.hostPlatform.system}-musl-gcc
    ''
  );
  binPath = lib.makeBinPath (lib.optionals useMusl [ musl-gcc ] ++ [ stdenv.cc ]);

  runtimeLibraryPath = lib.makeLibraryPath (
    [ cups ]
    ++ lib.optionals gtkSupport [
      cairo
      glib
      gtk3
    ]
  );

  graalvm-ce = stdenv.mkDerivation (
    {
      pname = "graalvm-ce";

      unpackPhase = ''
        runHook preUnpack

        mkdir -p "$out"

        # The tarball on Linux has the following directory structure:
        #
        #   graalvm-ce-java11-20.3.0/*
        #
        # while on Darwin it looks like this:
        #
        #   graalvm-ce-java11-20.3.0/Contents/Home/*
        #
        # We therefor use --strip-components=1 vs 3 depending on the platform.
        tar xf "$src" -C "$out" --strip-components=${if stdenv.hostPlatform.isLinux then "1" else "3"}

        # Sanity check
        if [ ! -d "$out/bin" ]; then
          echo "The `bin` is directory missing after extracting the graalvm"
          echo "tarball, please compare the directory structure of the"
          echo "tarball with what happens in the unpackPhase (in particular"
          echo "with regards to the `--strip-components` flag)."
          exit 1
        fi

        runHook postUnpack
      '';

      dontStrip = true;

      nativeBuildInputs = [
        unzip
        makeWrapper
      ]
      ++ lib.optional stdenv.hostPlatform.isLinux autoPatchelfHook;

      propagatedBuildInputs = [
        setJavaClassPath
        zlib
      ];

      buildInputs = lib.optionals stdenv.hostPlatform.isLinux [
        alsa-lib # libasound.so wanted by lib/libjsound.so
        fontconfig
        (lib.getLib stdenv.cc.cc) # libstdc++.so.6
        libx11
        libxext
        libxi
        libxrender
        libxtst
      ];

      postInstall =
        let
          cLibsFlags = lib.imap0 (i: _: "-H:CLibraryPath=${nativeImageCLibs}/${toString i}") cLibs;
          preservedNixVarFlags = [
            "-ENIX_BINTOOLS"
            "-ENIX_BINTOOLS_WRAPPER_TARGET_HOST_${stdenv.cc.suffixSalt}"
            "-ENIX_BUILD_CORES"
            "-ENIX_BUILD_TOP"
            "-ENIX_CC"
            "-ENIX_CC_WRAPPER_TARGET_HOST_${stdenv.cc.suffixSalt}"
            "-ENIX_CFLAGS_COMPILE"
            "-ENIX_HARDENING_ENABLE"
            "-ENIX_LDFLAGS"
          ]
          ++ lib.optionals stdenv.hostPlatform.isLinux [
            "-ELOCALE_ARCHIVE"
          ]
          ++ lib.optionals stdenv.hostPlatform.isDarwin [
            "-EDEVELOPER_DIR"
            "-EDEVELOPER_DIR_FOR_BUILD"
            "-EDEVELOPER_DIR_FOR_TARGET"
            "-EMACOSX_DEPLOYMENT_TARGET"
            "-EMACOSX_DEPLOYMENT_TARGET_FOR_BUILD"
            "-EMACOSX_DEPLOYMENT_TARGET_FOR_TARGET"
            "-ENIX_APPLE_SDK_VERSION"
          ];
          checkToolchainFlags = lib.optionals stdenv.hostPlatform.isDarwin [
            "-H:+UnlockExperimentalVMOptions"
            "-H:-CheckToolchain"
          ];
        in
        ''
          # jni.h expects jni_md.h to be in the header search path.
          ln -sf $out/include/linux/*_md.h $out/include/

          mkdir -p $out/share
          # move files in $out like LICENSE.txt
          # NOTE: The `release` file must be located at $JAVA_HOME/release
          find $out/ -maxdepth 1 -type f ! -name release -exec mv {} $out/share \;
          # symbolic link to $out/lib/svm/LICENSE_NATIVEIMAGE.txt
          rm -f $out/LICENSE_NATIVEIMAGE.txt

          # copy-paste openjdk's preFixup
          # Set JAVA_HOME automatically.
          mkdir -p $out/nix-support
          cat > $out/nix-support/setup-hook << EOF
          if [ -z "\''${JAVA_HOME-}" ]; then export JAVA_HOME=$out; fi
          EOF

          wrapProgram $out/bin/native-image \
            --prefix PATH : ${binPath} \
            --add-flags "${toString (cLibsFlags ++ preservedNixVarFlags ++ checkToolchainFlags)}"
        '';

      preFixup = lib.optionalString (stdenv.hostPlatform.isLinux) ''
        for bin in $(find "$out/bin" -executable -type f); do
          wrapProgram "$bin" --prefix LD_LIBRARY_PATH : "${runtimeLibraryPath}"
        done
      '';

      # keytool must already be patched when postFixup regenerates cacerts
      dontAutoPatchelf = true;

      postFixup =
        lib.optionalString stdenv.hostPlatform.isLinux ''
          autoPatchelf -- "$out"
        ''
        # regenerate the CA keystore from cacert, as openjdk does; native-image copies it into its images
        + lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
          pushd "$out/lib/security"
          rm cacerts
          JAVA_TOOL_OPTIONS="-Dkeystore.pkcs12.certProtectionAlgorithm=NONE -Dkeystore.pkcs12.macAlgorithm=NONE" \
            ${jre-generate-cacerts} "$out/bin/keytool" ${cacert}/etc/ssl/certs/ca-bundle.crt
          [ -s cacerts ] || { echo "failed to generate $out/lib/security/cacerts" >&2; exit 1; }
          popd
        '';

      doInstallCheck = true;
      installCheckPhase = ''
        runHook preInstallCheck

        ${
          # broken in darwin
          lib.optionalString stdenv.hostPlatform.isLinux ''
            echo "Testing Jshell"
            echo '1 + 1' | $out/bin/jshell
          ''
        }

        echo ${lib.escapeShellArg ''
          public class HelloWorld {
            public static void main(String[] args) {
              System.out.println("Hello World");
            }
          }
        ''} > HelloWorld.java
        $out/bin/javac HelloWorld.java

        # run on JVM with Graal Compiler
        echo "Testing GraalVM"
        $out/bin/java -XX:+UnlockExperimentalVMOptions -XX:+EnableJVMCI -XX:+UseJVMCICompiler HelloWorld | fgrep 'Hello World'

        echo "Ahead-Of-Time compilation"
        $out/bin/native-image -H:+ReportExceptionStackTraces -march=compatibility HelloWorld
        ./helloworld | fgrep 'Hello World'

        ${
          # -H:+StaticExecutableWithDynamicLibC is only available in Linux
          lib.optionalString (stdenv.hostPlatform.isLinux && !useMusl) ''
            echo "Ahead-Of-Time compilation with -H:+StaticExecutableWithDynamicLibC"
            $out/bin/native-image -H:+UnlockExperimentalVMOptions -H:+StaticExecutableWithDynamicLibC -march=compatibility HelloWorld
            ./helloworld | fgrep 'Hello World'
          ''
        }

        ${
          # --static is only available in x86_64 Linux
          lib.optionalString (stdenv.hostPlatform.isLinux && stdenv.hostPlatform.isx86_64 && useMusl) ''
            echo "Ahead-Of-Time compilation with --static and --libc=musl"
            $out/bin/native-image -march=compatibility --libc=musl --static HelloWorld
            ./helloworld | fgrep 'Hello World'
          ''
        }

        runHook postInstallCheck
      '';

      passthru = {
        home = graalvm-ce;
        updateScript = [
          ./update.sh
          "graalvm-ce"
        ];
      }
      // (args.passhtru or { });

      meta =

        (
          {
            homepage = "https://www.graalvm.org/";
            description = "High-Performance Polyglot VM";
            license = with lib.licenses; [
              upl
              gpl2
              classpathException20
              bsd3
            ];
            sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
            mainProgram = "java";
            teams = [ lib.teams.graalvm-ce ];
          }
          // (args.meta or { })
        );
    }
    // extraArgs
  );
in
graalvm-ce
