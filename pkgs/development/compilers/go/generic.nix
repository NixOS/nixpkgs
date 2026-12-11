{
  lib,
  stdenv,
  tzdata,
  replaceVars,
  iana-etc,
  mailcap,
  buildPackages,
  targetPackages,
  # for testing
  callPackage,
}:

lib.extendMkDerivation {
  constructDrv = stdenv.mkDerivation;
  excludeDrvArgNames = [
    "buildGoModule"
    "internalPIESupport"
  ];
  extendDrvArgs =
    finalAttrs:
    {
      patches ? [ ],
      buildGoModule,
      # An attrset representing the platforms the toolchain supports
      # PIE with internal linking for. The key is the GOOS; the value
      # is a list of GOARCHes.
      # Sourced from src/internal/platform/supported.go:InternalLinkPIESupported()
      internalPIESupport ? { },
      ...
    }:
    let
      goBootstrap = buildPackages.callPackage ./bootstrap124.nix { };

      isCross = !(lib.systems.equals stdenv.buildPlatform stdenv.hostPlatform);
    in
    {
      pname = "go";

      strictDeps = true;
      buildInputs =
        [ ]
        ++ lib.optionals stdenv.hostPlatform.isLinux [ stdenv.cc.libc.out ]
        ++ lib.optionals (stdenv.hostPlatform.libc == "glibc") [ stdenv.cc.libc.static ];

      depsTargetTarget = lib.optional stdenv.targetPlatform.isMinGW targetPackages.threads;

      postPatch = ''
        patchShebangs .
      '';

      patches = [
        (replaceVars ./iana-etc-1.25.patch {
          iana = iana-etc;
        })
        # Patch the mimetype database location which is missing on NixOS.
        # but also allow static binaries built with NixOS to run outside nix
        (replaceVars ./mailcap-1.17.patch {
          inherit mailcap;
        })
        # prepend the nix path to the zoneinfo files but also leave the original value for static binaries
        # that run outside a nix server
        (replaceVars ./tzdata-1.19.patch {
          inherit tzdata;
        })
        ./remove-tools-1.11.patch
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
      ]
      ++ patches
      # Rebuild avoidance
      ++ [ ./go-env-go_ldso.patch ];
<<<<<<< HEAD
=======
=======
        ./go-env-go_ldso.patch
      ]
      ++ patches;
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
        ./go-env-go_ldso.patch
      ]
      ++ patches;
=======
      ]
      ++ patches
      # Rebuild avoidance
      ++ [ ./go-env-go_ldso.patch ];
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

      env = {
        # These control the architectures we're building the toolchain itself for in make.bash.
        # Go's "target architecture" is our host.
        inherit (stdenv.hostPlatform.go) GOOS GOARCH GOARM;
        # GOHOSTOS/GOHOSTARCH must match the building system, not the host system.
        # Go will nevertheless build a for host system that we will copy over in
        # the install phase.
        GOHOSTOS = stdenv.buildPlatform.go.GOOS;
        GOHOSTARCH = stdenv.buildPlatform.go.GOARCH;

        GO386 = "softfloat"; # from Arch: don't assume sse2 on i686
        # Wasi does not support CGO
        # ppc64/linux CGO is incomplete/borked, and will likely not receive any further improvements
        # https://github.com/golang/go/issues/8912
        # https://github.com/golang/go/issues/13192
        CGO_ENABLED =
          if
            (
              stdenv.targetPlatform.isWasi
              || (stdenv.targetPlatform.isPower64 && stdenv.targetPlatform.isBigEndian)
            )
          then
            0
          else
            1;

        GOROOT_BOOTSTRAP = "${goBootstrap}/share/go";
      }
      // lib.optionalAttrs isCross {
        # Go's "target architecture" is our host, so these variables are the compilers for
        # building the toolchain for hostPlatform (passed as GOOS/GOARCH above)
        CC_FOR_TARGET = "${stdenv.cc}/bin/${stdenv.cc.targetPrefix}cc";
        CXX_FOR_TARGET = "${stdenv.cc}/bin/${stdenv.cc.targetPrefix}c++";
      }
      // lib.optionalAttrs (!lib.systems.equals stdenv.buildPlatform stdenv.targetPlatform) {
        # Prefer external linker for cross when CGO is supported, since
        # we haven't taught go's internal linker to pick the correct ELF
        # interpreter for cross
        # When CGO is not supported we rely on static binaries being built
        # since they don't need an ELF interpreter

        # Without an equivalent, pkgsStatic builds fail. See for some extra context
        # https://github.com/NixOS/nixpkgs/issues/582185

        # TODO: Clean this up. Out-of-tree users should almost never be hitting this case,
        # except through buildGoModule, so we have relative freedom in doing so.
        GO_EXTLINK_ENABLED = finalAttrs.env.CGO_ENABLED;
      };

      buildPhase = ''
        runHook preBuild
        export GOCACHE=$TMPDIR/go-cache
        if [ -f "$NIX_CC/nix-support/dynamic-linker" ]; then
          export GO_LDSO=$(cat $NIX_CC/nix-support/dynamic-linker)
        fi

        export PATH=$(pwd)/bin:$PATH

        ${lib.optionalString isCross ''
          # "Command line to run to compile C code for GOHOSTARCH."
          # Go's "host" is our buildPlatform.
          export CC=${buildPackages.stdenv.cc}/bin/cc
        ''}
        ulimit -a

        pushd src
        ./make.bash
        popd
        runHook postBuild
      '';

      preInstall = ''
        # Contains the wrong perl shebang when cross compiling,
        # since it is not used for anything we can deleted as well.
        rm src/regexp/syntax/make_perl_groups.pl
      ''
      + (
        let
          inherit (finalAttrs.env)
            GOHOSTOS
            GOHOSTARCH
            GOOS
            GOARCH
            ;
          # Not equivalent to isCross; e.g. x86_64-linux vs. musl64 have the same GOOS/GOARCH
          # Specifically exclude GOARM; it doesn't appear in the folder output names
          isCrossGo = GOHOSTOS != GOOS || GOHOSTARCH != GOARCH;
        in
        # When we're cross-compiling to another OS or architecture, Go puts our architecture's binaries as bin/go{,fmt},
        # and their binaries as bin/$goos_$goarch/go{,fmt}. We only want the host binaries, so when build/host GOOS/GOARCH differ,
        # move the host binaries over the build binaries. Also remove other stuff just for the build platform.
        lib.optionalString isCrossGo ''
          mv bin/*_*/* bin
          rmdir bin/*_*
          rm -rf pkg/${GOHOSTOS}_${GOHOSTARCH} pkg/tool/${GOHOSTOS}_${GOHOSTARCH}
        ''
      );

      installPhase = ''
        runHook preInstall
        mkdir -p $out/share/go
        cp -a bin pkg src lib misc api doc go.env VERSION $out/share/go
        mkdir -p $out/bin
        ln -s $out/share/go/bin/* $out/bin
        runHook postInstall
      '';

      disallowedReferences = [ goBootstrap ];

      passthru = {
        inherit goBootstrap;
        tests = callPackage ./tests.nix {
          go = finalAttrs.finalPackage;
          inherit buildGoModule;
        };

        # Tests whether this version of Go supports PIE when internally linking.
        # Internally linking is required when CGo is disabled, so this can be used to
        # determine if you should pass the flag enabling PIE.
        internalPIESupported = goAttrs: lib.elem goAttrs.GOARCH (internalPIESupport.${goAttrs.GOOS} or [ ]);
      };

      __structuredAttrs = true;

      meta = {
        changelog = "https://go.dev/doc/devel/release#go${lib.versions.majorMinor finalAttrs.version}";
        description = "Go Programming language";
        homepage = "https://go.dev/";
        license = lib.licenses.bsd3;
        teams = [ lib.teams.golang ];
        platforms =
          lib.platforms.darwin ++ lib.platforms.linux ++ lib.platforms.wasi ++ lib.platforms.freebsd;
        badPlatforms = [
          # Support for big-endian POWER < 8 was dropped in 1.9, but POWER8 users have less of a reason to run in big-endian mode than pre-POWER8 ones
          # So non-LE ppc64 is effectively unsupported, and Go SIGILLs on affordable ppc64 hardware
          # https://github.com/golang/go/issues/19074 - Dropped support for big-endian POWER < 8, with community pushback
          # https://github.com/golang/go/issues/73349 - upstream will not accept submissions to fix this
          "powerpc64-linux"
        ];
        mainProgram = "go";
        identifiers.cpeParts = lib.meta.cpeFullVersionWithVendor "golang" finalAttrs.version;
      };
    };
}
