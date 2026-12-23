{
  lib,
  stdenv,

  autoPatchelfHook,
  buildNpmPackage,
  copyDesktopItems,
  fetchFromGitHub,
  fetchNpmDeps,
  makeDesktopItem,
  rustPlatform,

  cargo,
  electron_43,
  ente-web,
  ffmpeg,
  imagemagick,
  makeWrapper,
  onnxruntime,
  rustc,
  vips,

  wasm-bindgen-cli_0_2_125,
  wasm-pack,

  nix-update-script,
}:
let
  version = "2.0.0";

  src = fetchFromGitHub {
    owner = "ente";
    repo = "ente";
    fetchSubmodules = true;
    sparseCheckout = [
      "desktop"
      "web"
      "rust"
    ];

    tag = "photos-desktop-v${version}";
    hash = "sha256-Px7R+Eya97YbmPJPp5PMCqW+vrpjlcqIKTv5bzVkHyQ=";
  };

  electron = electron_43;

  resourcesDir =
    if stdenv.hostPlatform.isDarwin then
      "$out/Applications/ente.app/Contents/Resources"
    else
      "$out/share/ente-desktop/resources";

  webCargoDeps = rustPlatform.fetchCargoVendor {
    inherit src;
    name = "ente-desktop-web-cargo-deps";
    sourceRoot = "${src.name}/rust";
    hash = "sha256-fc3R66M8XC6qsyASxtdlTGC4gsVBsIc4ddAUM4K1AJI=";
  };

  webNpmDeps = fetchNpmDeps {
    inherit src;
    name = "ente-desktop-web-npm-deps";
    sourceRoot = "${src.name}/web";
    hash = "sha256-PpXjKfh8nARayd26RhNtAvjZ8x7pZ7cT+QfjPTlcXiU=";
  };

  webApp =
    (ente-web.override {
      # This produces an eval error when we're out of sync with ente-web
      wasm-bindgen-cli_0_2_125 = wasm-bindgen-cli_0_2_125;
      extraBuildEnv = {
        _ENTE_IS_DESKTOP = "1";
      };
    }).overrideAttrs
      {
        inherit version src;
        npmDeps = webNpmDeps;
        cargoDeps = webCargoDeps;

        # The wasm package has been split into one workspace per app, which
        # ente-web does not handle yet.
        postPatch = ''
          chmod -R u+w ../rust

          substituteInPlace $(grep -lF "wasm-pack " packages/wasm/*/package.json) \
            --replace-fail "wasm-pack " ${lib.escapeShellArg "${wasm-pack}/bin/wasm-pack "}

        '';
      };
in
buildNpmPackage (finalAttrs: {
  pname = "ente-desktop";
  inherit version src;

  sourceRoot = "${finalAttrs.src.name}/desktop";

  npmDepsHash = "sha256-cMTBXQaTN0UzhRgpIxjQ/MfRB3Z9MSbtmoK50fSC7z0=";

  cargoDeps = webCargoDeps;
  cargoRoot = "../rust";

  nativeBuildInputs = [
    cargo
    imagemagick
    makeWrapper
    rustPlatform.cargoSetupHook
    rustc
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    autoPatchelfHook
    copyDesktopItems
  ];

  buildInputs = [
    (lib.getLib stdenv.cc.cc)
  ];

  # Path to vips, the N-API addon and onnxruntime (otherwise it looks within
  # the electron derivation)
  postPatch = ''
    substituteInPlace src/main/services/{image,ml-native,workers}.ts src/main.ts \
      --replace-fail "process.resourcesPath" "\"${resourcesDir}\""

    # The Rust workspace lives outside the `desktop` sourceRoot
    chmod -R u+w ../rust

    # Build the native addon with the vendored Rust dependencies.
    substituteInPlace package.json \
      --replace-fail '"npm run codegen:napi && tsc && electron-builder"' '"tsc && electron-builder"'
    # Use the Nix-built addon and system libraries instead of downloading them.
    substituteInPlace electron-builder.yml \
      --replace-fail "beforeBuild: scripts/beforeBuild.js" "" \
      --replace-fail "beforePack: scripts/beforePack.js" ""
    substituteInPlace src/main/services/ml-native.ts \
      --replace-fail "libonnxruntime.so.1.31.0" "libonnxruntime.so" \
      --replace-fail "libonnxruntime.1.31.0.dylib" "libonnxruntime.dylib"
  '';

  preConfigure = ''
    cp -R ${webApp}/ out/

    cp -R ${electron.dist} ./electron_dist
    chmod -R u+w ./electron_dist
  '';

  preBuild = ''
    npm exec -- napi build \
      --manifest-path ../rust/bindings/napi/photos/Cargo.toml \
      --target-dir ../rust/target \
      --release --strip --platform --no-js \
      --dts index.d.ts \
      --output-dir rust-bindings

    mkdir -p build/napi
    cp rust-bindings/*.node build/napi/
  '';

  npmBuildScript = "build-main";

  npmBuildFlags = [
    "--"
    "--dir"
    "--c.electronDist=./electron_dist"
    "--c.electronVersion=${electron.version}"
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    "--c.mac.identity=null"
    "--c.mac.notarize=false"
  ];

  installPhase = ''
    runHook preInstall

    ${lib.optionalString stdenv.hostPlatform.isDarwin ''
      mkdir -p $out/Applications
      cp -r dist/*/ente.app $out/Applications

      mkdir -p $out/bin
      ln -s $out/Applications/ente.app/Contents/MacOS/ente $out/bin/ente-desktop
    ''}

    ${lib.optionalString stdenv.hostPlatform.isLinux ''
      for size in 16 32 48 64 72 96 128 192 256 512 1024; do
        mkdir -p $out/share/icons/hicolor/"$size"x"$size"/apps
        convert -resize "$size"x"$size" build/icon.png $out/share/icons/hicolor/"$size"x"$size"/apps/ente-desktop.png
      done

      mkdir -p $out/share/ente-desktop
      cp -r dist/*/resources $out/share/ente-desktop

      # executable wrapper
      makeWrapper '${electron}/bin/electron' "$out/bin/ente-desktop" \
        --set ELECTRON_FORCE_IS_PACKAGED 1 \
        --set ELECTRON_IS_DEV 0 \
        --add-flags "${resourcesDir}/app.asar" \
        --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations --enable-wayland-ime=true}}"
    ''}

    ln -s ${vips}/bin/vips ${resourcesDir}/vips
    mkdir -p ${resourcesDir}/ffmpeg ${resourcesDir}/onnxruntime
    ln -s ${ffmpeg}/bin/ffmpeg ${resourcesDir}/ffmpeg/ffmpeg
    ln -s ${lib.getLib onnxruntime}/lib ${resourcesDir}/onnxruntime/${
      if stdenv.hostPlatform.isAarch64 then "arm64" else "x64"
    }

    runHook postInstall
  '';

  # The desktop item properties should be kept in sync with data from upstream:
  # https://github.com/ente/ente/blob/main/desktop/electron-builder.yml
  desktopItems = lib.optionals (!stdenv.hostPlatform.isDarwin) [
    (makeDesktopItem {
      name = "ente-desktop";
      desktopName = "Ente";
      exec = "ente-desktop %U";
      terminal = false;
      type = "Application";
      icon = "ente-desktop";
      mimeTypes = [
        "x-scheme-handler/ente"
      ];
      categories = [
        "Photography"
      ];
    })
  ];

  passthru = {
    inherit webApp;
    updateScript = nix-update-script {
      extraArgs = [
        "--version-regex"
        "photos-desktop-v(.*)"
        "--subpackage"
        "webApp"
      ];
    };
  };

  meta = {
    description = "Desktop (Electron) client for Ente Photos";
    homepage = "https://ente.io/";
    changelog = "https://github.com/ente/photos-desktop/releases";
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [
      pinpox
      Br1ght0ne
      wrench-exile-legacy
    ];
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
      "aarch64-darwin"
    ];
  };
})
