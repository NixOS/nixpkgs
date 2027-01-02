{
  lib,
  stdenv,
  fetchFromGitHub,
  autoPatchelfHook,
  nodejs,
  pnpm_10,
  fetchPnpmDeps,
  pnpmConfigHook,
  procps,
  makeBinaryWrapper,
  runCommand,
  versionCheckHook,
  nix-update-script,

  cargo,
  rustc,
  pkg-config,
  cargo-tauri,

  at-spi2-core,
  cairo,
  dbus,
  gdk-pixbuf,
  glib,
  glib-networking,
  gsettings-desktop-schemas,
  gst_all_1,
  gtk3,
  libayatana-appindicator,
  librsvg,
  libsoup_3,
  pango,
  webkitgtk_4_1,
  xz,
}:

let
  gstPlugins = [
    cargo-tauri.gst-plugin
    gst_all_1.gstreamer.out
    gst_all_1.gst-plugins-base
    gst_all_1.gst-plugins-good
    gst_all_1.gst-plugins-bad
    gst_all_1.gst-libav
  ];

  gstPluginPath = lib.makeSearchPath "lib/gstreamer-1.0" gstPlugins;

  gsettingsSchemasPath = lib.concatStringsSep ":" [
    "${gsettings-desktop-schemas}/share/gsettings-schemas/${gsettings-desktop-schemas.name}"
    "${gtk3}/share/gsettings-schemas/${gtk3.name}"
  ];

  runtimeLibraries = [
    at-spi2-core
    cairo
    dbus
    gdk-pixbuf
    glib
    gtk3
    libayatana-appindicator
    libsoup_3
    pango
    webkitgtk_4_1
  ];

  runtimeLibraryPath = lib.makeLibraryPath runtimeLibraries;

  runtimePath = lib.makeBinPath [
    nodejs
    pnpm_10
    procps
    cargo
    rustc
    stdenv.cc
    pkg-config
  ];
in
stdenv.mkDerivation (finalAttrs: {
  pname = "pake";
  version = "3.23.0";

  src = fetchFromGitHub {
    owner = "tw93";
    repo = "Pake";
    tag = "V${finalAttrs.version}";
    hash = "sha256-l0KxW7ciiAqHJF9dBSLCiBJ1yVaV8wNfHDzaVCv60yQ=";
  };

  patches = [
    ./fix-nix-build-workspace-and-cache.patch
    # Compiled Pake apps run standalone outside the CLI wrapper.
    ./fix-linux-runtime-env.patch
  ];

  postPatch = ''
    substituteInPlace src-tauri/src/main.rs \
      --subst-var-by GIO_EXTRA_MODULES "${glib-networking}/lib/gio/modules" \
      --subst-var-by GST_PLUGIN_SYSTEM_PATH_1_0 "${gstPluginPath}" \
      --subst-var-by GSETTINGS_SCHEMAS_PATH "${gsettingsSchemasPath}" \
      --subst-var-by GDK_PIXBUF_MODULE_FILE "${librsvg}/lib/gdk-pixbuf-2.0/2.10.0/loaders.cache"
  '';

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs) pname version src;
    pnpm = pnpm_10;
    fetcherVersion = 3;
    hash = "sha256-qDTVtZ1raQawNDkMgxgRXkUFTSojHfL2tDzJJK9mSw0=";
  };

  nativeBuildInputs = [
    autoPatchelfHook
    nodejs
    pnpmConfigHook
    pnpm_10
    makeBinaryWrapper
  ];

  # Needed by prebuilt @tauri-apps/cli and sharp native addons.
  buildInputs = [
    stdenv.cc.cc.lib
    xz
  ];

  autoPatchelfIgnoreMissingDeps =
    lib.optionals (!stdenv.hostPlatform.isMusl) [ "libc.musl-*.so.*" ]
    ++ lib.optionals stdenv.hostPlatform.isMusl [ "libc.so.6" ];

  strictDeps = true;
  __structuredAttrs = true;

  buildPhase = ''
    runHook preBuild

    pnpm run cli:build
    CI=true pnpm prune --prod
    find node_modules -xtype l -delete

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/lib/pake $out/bin
    cp -r dist node_modules package.json pnpm-lock.yaml src-tauri $out/lib/pake/

    makeBinaryWrapper ${lib.getExe nodejs} $out/bin/pake \
      --add-flag "$out/lib/pake/dist/cli.js" \
      --prefix PATH : "${runtimePath}" \
      --prefix PKG_CONFIG_PATH : "${lib.makeSearchPathOutput "dev" "lib/pkgconfig" runtimeLibraries}:${
        lib.makeSearchPathOutput "dev" "share/pkgconfig" runtimeLibraries
      }" \
      --suffix RUSTFLAGS " " "-C link-arg=-Wl,-rpath,${runtimeLibraryPath}" \
      --set-default npm_config_manage_package_manager_versions "false" \
      --set-default NO_UPDATE_NOTIFIER "1" \
      --set-default TAURI_LINUX_AYATANA_APPINDICATOR "1" \
      --set-default PAKE_DEFAULT_TARGETS "deb"

    runHook postInstall
  '';

  nativeInstallCheckInputs = [
    versionCheckHook
  ];
  versionCheckProgramArg = "--version";
  doInstallCheck = true;

  postInstallCheck = ''
    $out/lib/pake/node_modules/.bin/tauri --version
    ${lib.getExe nodejs} --input-type=module -e "import { createRequire } from 'node:module'; const sharp = createRequire('$out/lib/pake/package.json')('sharp'); console.log(sharp.versions);"
  '';

  passthru = {
    tests.cli =
      runCommand "${finalAttrs.pname}-cli-test"
        {
          nativeBuildInputs = [ finalAttrs.finalPackage ];
        }
        ''
          export HOME="$TMPDIR"
          pake --help >/dev/null
          set +e
          output="$(pake --json)"
          rc=$?
          set -e
          test "$rc" -eq 2
          echo "$output" | grep -q '"code":"INVALID_INPUT"'
          touch "$out"
        '';
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Turn any webpage into a desktop app with Rust and Tauri";
    homepage = "https://github.com/tw93/Pake";
    changelog = "https://github.com/tw93/Pake/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ rebizzz ];
    mainProgram = "pake";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
})
