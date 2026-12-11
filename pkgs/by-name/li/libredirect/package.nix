{
  lib,
  stdenv,
  bintools-unwrapped,
  llvmPackages,
  coreutils,
}:

if stdenv.hostPlatform.isStatic then
  throw ''
    libredirect is not available on static builds.

    Please fix your derivation to not depend on libredirect on static
    builds, using something like following:

      nativeBuildInputs =
        lib.optional (!stdenv.buildPlatform.isStatic) libredirect;

    and disable tests as necessary, although fixing tests to work without
    libredirect is even better.

    libredirect uses LD_PRELOAD feature of dynamic loader and does not
    work on static builds where dynamic loader is not used.
  ''
else
  stdenv.mkDerivation {
    pname = "libredirect";
    version = "0";

    unpackPhase = ''
      cp ${./libredirect.c} libredirect.c
      cp ${./test.c} test.c
    '';

    outputs = [
      "out"
      "hook"
    ];

    libName = "libredirect" + stdenv.hostPlatform.extensions.sharedLibrary;

    buildPhase = ''
      runHook preBuild

      ${
        if stdenv.hostPlatform.isDarwin then
          ''
            # We need the unwrapped binutils and clang:
            # We also want to build a fat library with x86_64, arm64, arm64e in there.
            # Because we use the unwrapped tools, we need to provide -isystem for headers
            # and the library search directory for libdl.
            # We can't build this on x86_64, because the libSystem we point to doesn't
            # like arm64(e).
            PATH=${bintools-unwrapped}/bin:${llvmPackages.clang-unwrapped}/bin:$PATH \
              clang -arch x86_64 -arch arm64 -arch arm64e \
              -isystem "$SDKROOT/usr/include" \
              -isystem ${lib.getLib llvmPackages.libclang}/lib/clang/*/include \
              "-L$SDKROOT/usr/lib" \
              -Wl,-install_name,$out/lib/$libName \
              -Wall -std=c99 -O3 -fPIC libredirect.c \
              -shared -o "$libName"
          ''
        else if stdenv.hostPlatform.isDarwin then
          ''
            $CC -Wall -std=c99 -O3 -fPIC libredirect.c \
              -Wl,-install_name,$out/lib/$libName \
              -shared -o "$libName"
          ''
        else
          ''
            $CC -Wall -std=c99 -O3 -fPIC libredirect.c \
              -shared -o "$libName"
          ''
      }

      if [ -n "$doInstallCheck" ]; then
        $CC -Wall -std=c99 \
          ${lib.optionalString (!stdenv.hostPlatform.isDarwin) "-D_GNU_SOURCE"} \
          -O3 test.c -o test
      fi

      runHook postBuild
    '';

    # We want to retain debugging info to be able to use GDB on libredirect.so
    # to more easily investigate which function overrides are missing or why
    # existing ones do not have the intended effect.
    dontStrip = true;

    installPhase = ''
      runHook preInstall

      install -vD "$libName" "$out/lib/$libName"

    ''
    + lib.optionalString stdenv.hostPlatform.isDarwin ''
      # dylib will be rejected unless dylib rpath gets explicitly set
      install_name_tool \
        -change $libName $out/lib/$libName \
        $out/lib/$libName
    ''
    + ''
      # Provide a setup hook that injects our library into every process.
      mkdir -p "$hook/nix-support"
      cat <<SETUP_HOOK > "$hook/nix-support/setup-hook"
      echo "Setting up libredirect"
      ${
        if stdenv.hostPlatform.isDarwin then
          ''
            export DYLD_INSERT_LIBRARIES="$out/lib/$libName"
          ''
        else
          ''
            export LD_PRELOAD="$out/lib/$libName"
          ''
      }
      SETUP_HOOK

      runHook postInstall
    '';

    doInstallCheck = true;

    installCheckPhase = ''
      (
        source "$hook/nix-support/setup-hook"
        NIX_REDIRECTS="/foo/bar/test=${coreutils}/bin/true:/bar/baz=$(mktemp -d):/run/sock=$PWD/test.sock" ./test
      )
    '';

    meta = {
      platforms = lib.platforms.unix;
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
      license = lib.licenses.mit;
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
      license = lib.licenses.mit;
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
      description = "LD_PRELOAD library to intercept and rewrite the paths in glibc calls";
      longDescription = ''
        libredirect is an LD_PRELOAD library to intercept and rewrite the paths in
        glibc calls based on the value of $NIX_REDIRECTS, a colon-separated list
        of path prefixes to be rewritten, e.g. "/src=/dst:/usr/=/nix/store/".
      '';
    };
  }
