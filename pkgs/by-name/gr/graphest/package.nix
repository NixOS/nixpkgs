{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  fetchpatch,
  fetchYarnDeps,
  yarnConfigHook,
  yarnBuildHook,
  yarnInstallHook,
  replaceVars,
  copyDesktopItems,
  makeDesktopItem,
  makeBinaryWrapper,
  nix-update-script,
  nodejs,
  electron,
  gnum4,
  blas,
  darwin,
  flint,
  fftwFloat,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "graphest";
  version = "2.6.2";

  src = fetchFromGitHub {
    owner = "unageek";
    repo = "graphest";
    tag = "v${finalAttrs.version}";
    hash = "sha256-6bNHawzWKKMeeyvsnsfoVnBDxDfrWTw1bS7NNNJnsUU=";
  };

  __structuredAttrs = true;
  strictDeps = true;

  patches = [
    # specify what files should be installed in package.json (https://github.com/unageek/graphest/pull/1000)
    # not accepted by upstream because the developer did not intend to publish as an npm package
    (fetchpatch {
      name = "npm-files";
      url = "https://github.com/unageek/graphest/commit/1d1b8ee610a55bf9465a630499c6b0f6e9a66689.patch";
      hash = "sha256-5PU9iPy6gfesl40piRTw9+QMNf4GSGASYs8ZTLedS7o=";
    })

    ./disable-auto-update.patch
  ];

  nativeBuildInputs = [
    copyDesktopItems
    makeBinaryWrapper
    yarnConfigHook
    yarnBuildHook
    yarnInstallHook
    nodejs
  ]
  ++ lib.optional stdenv.hostPlatform.isDarwin darwin.autoSignDarwinBinariesHook;

  yarnOfflineCache = fetchYarnDeps {
    yarnLock = finalAttrs.src + "/yarn.lock";
    hash = "sha256-tqAHPY+9GPg/XDfl3R5Gk1mdqm5Sn16ZOrFMT+X/JOc=";
  };
  env.ELECTRON_SKIP_BINARY_DOWNLOAD = 1;

  preBuild = ''
    # do not set this in env because it must not be present in the configure phase
    export NODE_ENV=production
  '';
  yarnBuildScript = "build:app";

  checkPhase = ''
    runHook preCheck

    yarn test

    runHook postCheck
  '';

  postInstall = ''
    ln -s ${finalAttrs.passthru.graph}/bin/* -t $out/lib/node_modules/graphest/dist

    makeWrapper ${lib.getExe electron} $out/bin/Graphest \
      --add-flags $out/lib/node_modules/graphest \
      --inherit-argv0

    install -Dm444 build/icon.png $out/share/icons/hicolor/1024x1024/apps/graphest.png
    install -Dm444 ${./mime.xml} $out/share/mime/packages/graphest.xml
  ''
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    mkdir -p $out/Applications/Graphest.app/Contents/MacOS
    ln -s $out/bin/Graphest $out/Applications/Graphest.app/Contents/MacOS/Graphest
    install -Dm444 build/icon.icns $out/Applications/Graphest.app/Contents/Resources/icon.icns
    install -Dm444 ${
      # This is adapted from the extracted contents of the dmg package.
      # It should be generated from electron-builder.json,
      # but apparently electron-builder does not have a functionality for just generating Info.plist instead of everything.
      replaceVars ./Info.plist {
        version = builtins.elemAt (builtins.match "([^\\-]+).*" finalAttrs.version) 0;
      }
    } $out/Applications/Graphest.app/Contents/Info.plist
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "graphest";
      desktopName = "Graphest";
      exec = "Graphest %u";
      icon = "graphest";
      categories = [
        "Science"
        "Math"
      ];
      comment = finalAttrs.meta.description;
      mimeTypes = [
        "x-scheme-handler/graphest"
        "application/x-graphest"
      ];
    })
  ];

  passthru = {
    updateScript = nix-update-script {
      extraArgs = [ "--subpackage=graph" ];
    };

    # The dependencies of graphest-fftw-sys and graphest-arb-sys need to be static.
    fftwFloatStatic = fftwFloat.override {
      withStatic = true;
    };
    flintStatic =
      (flint.override {
        withStatic = true;
        withBlas = true; # Some functions used by Graphest require BLAS
      }).overrideAttrs
        {
          # Match graphest-flint-sys. FLINT 3.6 lacks the inverse incomplete beta and gamma functions.
          # Remove after flint is upgraded to 3.7.
          version = "3.6.0-unstable-2026-12-20";
          src = fetchFromGitHub {
            owner = "flintlib";
            repo = "flint";
            rev = "e04444e3147165ce78dacdf667f31c336102a844";
            hash = "sha256-Jw9jLY9nv3SN/DiGZ8eS+jbPO9cPP5inbf+qGFwwCgQ=";
          };
          patches = [
            (finalAttrs.src + "/rust/graphest-flint-sys/patches/elliptic_pi_n_gt_1.patch")
            (finalAttrs.src + "/rust/graphest-flint-sys/patches/gamma_taylor_propagated_error.patch")
          ];
        };

    graph = rustPlatform.buildRustPackage {
      pname = "graphest-graph";
      inherit (finalAttrs) version src;

      __structuredAttrs = true;
      strictDeps = true;

      patches = [
        # Use libraries from nixpkgs instead of trying to download them
        (replaceVars ./dependencies.patch {
          fftwLib = finalAttrs.passthru.fftwFloatStatic.out;
          fftwDev = finalAttrs.passthru.fftwFloatStatic.dev;
          flint = finalAttrs.passthru.flintStatic.out;
        })
      ];

      nativeBuildInputs = [
        gnum4 # used by build script of gmp-mpfr-sys
        rustPlatform.bindgenHook # used by build script of graphest-fftw-sys and graphest-arb-sys even on linux
      ];

      buildInputs = [
        blas # needed here because -lblas is added to RUSTFLAGS
      ];

      cargoHash = "sha256-I2x0Zwb695BrVqbL3Ara1DZeHgK+4R/2ZNgrfgsZQ28=";

      env = {
        RUSTC_BOOTSTRAP = 1; # smallvec: error[E0554]: `#![feature]` may not be used on the stable release channel
        RUSTFLAGS =
          "-lblas" # add -lblas to fix linking error regarding the function cblas_dgemm (bug of flint maybe???)
          # inari: error: RUSTFLAGS='-Ctarget-cpu=haswell' or later is required.
          + lib.optionalString stdenv.hostPlatform.isx86 " -Ctarget-cpu=haswell";
      };

      preCheck = ''
        # see rust/tests/graph.rs; executable path is hardcoded to be in target/release
        ln -s ../${stdenv.targetPlatform.rust.rustcTargetSpec}/release/graph -t target/release
      '';

      meta = finalAttrs.meta // {
        # See README of https://github.com/unageek/inari:
        # limited to platforms that are supported by the gmp-mpfr-sys crate.
        broken = stdenv.hostPlatform.isMsvc;
        mainProgram = "graph";
      };
    };
  };

  meta = {
    description = "Graphing calculator that can faithfully plot arbitrary mathematical relations";
    homepage = "https://github.com/unageek/graphest";
    changelog = "https://github.com/unageek/graphest/releases";
    downloadPage = "https://github.com/unageek/graphest/releases";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ ulysseszhan ];
    mainProgram = "Graphest";
  };
})
