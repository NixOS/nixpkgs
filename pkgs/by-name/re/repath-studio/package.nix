{
  lib,
  stdenv,

  buildNpmPackage,
  fetchFromGitHub,
  runCommand,
  pkg-config,
  electron,
  chromium,
  libicns,
  cacert,
  clojure,
  git,
  vips,
  python3,
  xvfb-run,

  writeShellScriptBin,
  writableTmpDirAsHomeHook,
  copyDesktopItems,
  makeDesktopItem,
  makeWrapper,

  nixosTests,
}:
let
  jediSrc = fetchFromGitHub {
    owner = "davidhalter";
    repo = "jedi";
    rev = "v0.19.2"; # updateScript
    hash = "sha256-2nDQJS6LIaq91PG3Av85OMFfs1ZwId00K/kvog3PGXE=";
    fetchSubmodules = true;
  };

  parsoSrc = fetchFromGitHub {
    owner = "davidhalter";
    repo = "parso";
    rev = "v0.8.6"; # updateScript
    hash = "sha256-SKXVU19zCYpPik8QF/r2J9V4+ygGiDPEc9Xv6qRb4dM=";
  };

  pyodideWheels =
    runCommand "pyodide-wheels"
      {
        nativeBuildInputs = with python3.pkgs; [
          build
          flit-core
          setuptools
          wheel
        ];
      }
      ''
        mkdir -p $out
        cp -r ${jediSrc} jedi && chmod -R u+w jedi
        python -m build --wheel --no-isolation jedi --outdir $out
        cp -r ${parsoSrc} parso && chmod -R u+w parso
        python -m build --wheel --no-isolation parso --outdir $out
      '';
in
buildNpmPackage (finalAttrs: {
  pname = "repath-studio";
  version = "0.4.32";

  src = fetchFromGitHub {
    owner = "repath-studio";
    repo = "repath-studio";
    tag = "v${finalAttrs.version}";
    hash = "sha256-2HscbgymwiZy9EHRQSBnWZ8CEnMJFPkvWetHuzuhy4c=";
  };

  patches = [
    ./0001-disable-auto-update-check.patch
    # outputHash of clojureHome changes each time `clojure` is updated
    # https://github.com/ngi-nix/ngipkgs/pull/1727#discussion_r2470180998
    ./0002-pin-clojure.patch
    # checks have become flaky in nix build sandbox, increase timeout and disable dev/shm for chrome
    ./0003-fix-karma-sandbox.patch
    # pyodide wheels are built locally from source
    ./0004-use-local-pyodide-wheels.patch
  ];

  makeCacheWritable = true;

  npmDepsHash = "sha256-La53wtZf5fcfdI9WjjaaGqI2vnrdcGjE4PVNjq4yG8o=";

  nativeBuildInputs = [
    finalAttrs.passthru.clojureWithHome
    makeWrapper
    copyDesktopItems
    pkg-config # sharp
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    libicns
  ];

  # For 'sharp' dependency, otherwise it will try to build it
  buildInputs = [ vips ];

  env = {
    ELECTRON_SKIP_BINARY_DOWNLOAD = true;
    PUPPETEER_SKIP_DOWNLOAD = true;
  }
  // lib.optionalAttrs stdenv.hostPlatform.isDarwin {
    # Prevent "unable to get local issuer certificate" error
    NODE_EXTRA_CA_CERTS = "${cacert}/etc/ssl/certs/ca-bundle.crt";
  };

  postPatch = ''
    substituteInPlace shadow-cljs.edn \
      --replace-fail ":shadow-git-inject/version" '"v${finalAttrs.version}"'

    mkdir -p resources/public/pyodide src/generated
    cp ${pyodideWheels}/*.whl resources/public/pyodide/
    chmod -R u+w resources/public/pyodide
  '';

  buildPhase = ''
    runHook preBuild

    electron_dist="$(mktemp -d)"
    cp -r ${electron.dist}/. "$electron_dist"
    chmod -R u+w "$electron_dist"

    npm run build
    rm -rf .shadow-cljs .cpcache android ios
    ${lib.optionalString stdenv.hostPlatform.isDarwin ''
      mkdir -p build
      png2icns build/icon.icns resources/public/img/icon.png
    ''}
    npm exec electron-builder -- --dir \
      -c.electronDist="$electron_dist" \
      -c.electronVersion=${electron.version} \
      -c.mac.identity=null \
      ${lib.optionalString stdenv.hostPlatform.isDarwin "-c.mac.icon=build/icon.icns"}

    runHook postBuild
  '';

  # NOTE: use "--set-default ELECTRON_ENABLE_LOGGING 1" to debug
  installPhase = ''
    runHook preInstall

    ${
      if stdenv.hostPlatform.isDarwin then
        # bash
        ''
          mkdir -p $out/Applications
          cp -r "dist/mac"*"/Repath Studio.app" "$out/Applications"
          makeWrapper "$out/Applications/Repath Studio.app/Contents/MacOS/Repath Studio" "$out/bin/repath-studio" \
            --prefix PATH : ${lib.makeBinPath [ python3 ]}
        ''
      else
        # bash
        ''
          mkdir -p $out/share/{repath-studio,icons/hicolor/scalable/apps}
          cp -r dist/*-unpacked/resources/app.asar* $out/share/repath-studio/
          cp resources/public/img/icon.svg $out/share/icons/hicolor/scalable/apps/repath-studio.svg

          makeWrapper '${lib.getExe electron}' "$out/bin/repath-studio" \
            --add-flags "$out/share/repath-studio/app.asar" \
            --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations}}" \
            --set-default ELECTRON_FORCE_IS_PACKAGED 1 \
            --prefix PATH : ${lib.makeBinPath [ python3 ]} \
            --inherit-argv0
        ''
    }

    runHook postInstall
  '';

  # heavy karma unit tests are moved to passthru.tests.unit
  doCheck = false;

  desktopItems = [
    (makeDesktopItem {
      name = "Repath Studio";
      desktopName = "Repath Studio";
      exec = "repath-studio %U";
      type = "Application";
      terminal = false;
      icon = "repath-studio";
      comment = "Vector graphics editor, that combines procedural tooling with traditional design workflows";
      categories = [ "Graphics" ];
    })
  ];

  passthru = {
    # this was taken and adapted from "logseq" package's nixpkgs derivation
    clojureHome = stdenv.mkDerivation {
      name = "repath-studio-${finalAttrs.version}-clojure-home";
      inherit (finalAttrs) src patches;

      nativeBuildInputs = [
        cacert
        clojure
        git
      ];

      buildPhase = ''
        runHook preBuild

        mkdir -p "$out"
        export HOME="$out"
        export JAVA_TOOL_OPTIONS="-Duser.home=$out"

        # -P       -> resolve all normal deps
        # -M:alias -> resolve extra-deps of the listed aliases
        clojure -P
        clojure -M:dev

        runHook postBuild
      '';

      installPhase = ''
        runHook preInstall

        # copied from buildMavenPackage
        # keep only *.{pom,jar,sha1,nbm} and delete all ephemeral files with lastModified timestamps inside
        find "$out/.m2/repository" -type f \( \
          -name \*.lastUpdated \
          -o -name resolver-status.properties \
          -o -name _remote.repositories \) \
          -delete

        # remove .git pointers to the bare repos in _repos
        find "$out/.gitlibs/libs" -type f -name .git -delete

        # keep only the bare repo config files so the clojure CLI doesn't want to fetch the repos again
        # but make them be empty for reproducibility
        find "$out/.gitlibs/_repos" -type f -name "config" -print0 | while read -d "" f; do
          rm -rf "$(dirname "$f")"
          mkdir "$(dirname "$f")"
          touch "$f"
        done

        # recreate .clojure with empty settings
        rm -r "$out/.clojure"
        mkdir -p "$out/.clojure/tools"
        echo "{}" > "$out/.clojure/deps.edn"
        echo "{}" > "$out/.clojure/tools/tools.edn"

        runHook postInstall
      '';

      dontFixup = true;

      outputHash = "sha256-9q9nC/13n0Sxuk4LONIFZuy9H5Axemq+rfz2+mivmJw=";
      outputHashMode = "recursive";
      outputHashAlgo = "sha256";
    };

    clojureWithHome = writeShellScriptBin "clojure" ''
      export HOME="${finalAttrs.passthru.clojureHome}"
      export JAVA_TOOL_OPTIONS="-Duser.home=${finalAttrs.passthru.clojureHome}"
      exec ${lib.getExe' clojure "clojure"} "$@"
    '';

    updateScript = ./update.sh;
    inherit jediSrc parsoSrc;
  }
  # chromium is unavailable on Darwin, and firefox/electron cannot run in the macOS nix sandbox
  // lib.optionalAttrs (lib.meta.availableOn stdenv.hostPlatform chromium) {
    tests = {
      inherit (nixosTests) repath-studio;
      unit = finalAttrs.finalPackage.overrideAttrs (prev: {
        pname = "repath-studio-tests";

        nativeCheckInputs = [
          writableTmpDirAsHomeHook
          xvfb-run
        ];

        dontBuild = true;
        dontInstall = true;
        dontFixup = true;
        doCheck = true;

        checkPhase = /* sh */ ''
          runHook preCheck

          electron_dist="$(mktemp -d)"
          cp -r ${electron.dist}/. "$electron_dist"
          chmod -R u+w "$electron_dist"

          export ELECTRON_OVERRIDE_DIST_PATH="$electron_dist"
          export PUPPETEER_EXECUTABLE_PATH=${lib.getExe chromium}
          export CHROME_BIN=${lib.getExe chromium}
          npm run test
          unset ELECTRON_OVERRIDE_DIST_PATH

          mkdir -p "$out"
          if [ -d target/junit ]; then
            cp -r target/junit "$out/"
          fi

          runHook postCheck
        '';
      });
    };
  };

  meta = {
    changelog = "https://github.com/repath-studio/repath-studio/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    description = "Cross-platform vector graphics editor, that combines procedural tooling with traditional design workflows";
    homepage = "https://repath.studio";
    downloadPage = "https://github.com/repath-studio/repath-studio";
    license = lib.licenses.agpl3Only;
    mainProgram = "repath-studio";
    maintainers = with lib.maintainers; [ phanirithvij ];
    teams = with lib.teams; [ ngi ];
    platforms = electron.meta.platforms;
  };
})
