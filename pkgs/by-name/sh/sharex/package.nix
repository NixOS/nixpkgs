{
  lib,
  stdenv,
  rustPackages_1_100,
  fetchFromGitHub,
  lld,
  makeWrapper,
  pkg-config,
  python3,
  ffmpeg,
  fontconfig,
  freetype,
  libdrm,
  libgbm,
  libGL,
  libxkbcommon,
  onnxruntime,
  pipewire,
  sqlite,
  vulkan-loader,
  wayland,
  libx11,
  libxcb,
  libxcursor,
  libxext,
  libxfixes,
  libxi,
  libxrandr,
  versionCheckHook,
  nix-update-script,
}: let
  # GPUI uses std::mem::DropGuard, stabilized in Rust 1.100.
  inherit (rustPackages_1_100) rustPlatform;

  # Libraries GPUI, wgpu and the capture backends load with dlopen at run time, plus the ones linked directly.
  runtimeLibraries = [
    fontconfig
    freetype
    libdrm
    libgbm
    libGL
    libxkbcommon
    pipewire
    vulkan-loader
    wayland
    libx11
    libxcb
    libxcursor
    libxext
    libxfixes
    libxi
    libxrandr
  ];

  # nixpkgs' default ffmpeg has no XCB grabbing; recording on X11 uses x11grab. macOS records through AVFoundation.
  ffmpeg' =
    if stdenv.hostPlatform.isLinux
    then
      ffmpeg.override {
        withXcb = true;
        withXcbShape = true;
        withXcbShm = true;
        withXcbxfixes = true;
      }
    else ffmpeg;

  # The [patch.crates-io] git crates keep paths into their own repositories, which the cargo vendor
  # directory does not have (see postPatch). The revisions must match Cargo.lock.
  gpuiFastSource = fetchFromGitHub {
    owner = "ShareX";
    repo = "gpui-fast";
    rev = "fc72cf9861fd0112d73d33a94ebeac0271311e0c";
    hash = "sha256-WHjAw51ncbLqe4/ucE4ifP1hrBwFUSShgmxT/yV3iK0=";
  };
  gpuiKitSource = fetchFromGitHub {
    owner = "ShareX";
    repo = "gpui-kit";
    rev = "0b5d5a9a3f7efaa342d316a91a5d9fde47bfb60f";
    hash = "sha256-nTLzx9BizOVBOc83+woX4JmX0HuO3hvpDegz/1OYJQ0=";
  };
in
  rustPlatform.buildRustPackage (finalAttrs: {
    pname = "sharex";
    version = "0.2.1";

    __structuredAttrs = true;

    src = fetchFromGitHub {
      owner = "ShareX";
      repo = "ShareX-Rust";
      tag = "v${finalAttrs.version}";
      hash = "sha256-VCLe2JOaSuJEzD/9IXo8J5e9RQoskaaJHIvXAfKbY4o=";
    };

    cargoHash = "sha256-kBMXKSiSQpcwfuJ4mtGEDmWAyiVaVyEaF6T02kv6JSk=";

    cargoBuildFlags = [
      "-p"
      "sharex"
      "-p"
      "sharex-trigger"
      "-p"
      "sharex-native-messaging-host"
    ];

    # GPUI Kit builds GPUI's Metal shaders at run time (gpui-fast-platform's runtime_shaders), so the build does
    # not need Xcode's proprietary Metal compiler.
    nativeBuildInputs =
      [
        pkg-config
        python3
        rustPlatform.bindgenHook
      ]
      ++ lib.optionals stdenv.hostPlatform.isDarwin [
        lld
        makeWrapper
      ];

    buildInputs =
      lib.optionals stdenv.hostPlatform.isLinux runtimeLibraries
      ++ [
        # cargoSetupHook sets LIBSQLITE3_SYS_USE_PKG_CONFIG, so rusqlite links this instead of its bundled copy.
        sqlite
      ];

    env =
      {
        # sharex-onnx's build script would otherwise download Microsoft's ONNX Runtime; nixpkgs' is used instead.
        SHAREX_ONNXRUNTIME_SKIP_DOWNLOAD = "1";
      }
      // lib.optionalAttrs stdenv.hostPlatform.isDarwin {
        # As for zed-editor: the executable is about as large as an ARM64 branch reaches, and nixpkgs' ld64 does not
        # insert the branch islands that then needs.
        NIX_CFLAGS_LINK = "-fuse-ld=lld";
      };

    # The tests read fixtures from the legacy/ tree and some need a display.
    doCheck = false;

    # The patched git crates keep paths into their repository (`../../crates/gpui/build.rs`,
    # `../assets/assets`, `../../themes`, ...). Vendoring extracts each crate on its own, so restore the
    # layout those paths expect in the writable vendor copy made by cargoSetupHook.
    postPatch = ''
      gpuiKitDir=$(dirname "$cargoDepsCopy"/source-git-*/gpui-kit-assets-*)
      [ -d "$gpuiKitDir" ] && [ -d "$cargoDepsCopy"/source-git-*/gpui-fast-linux-* ] || {
        echo "unexpected vendor layout under $cargoDepsCopy" >&2
        exit 1
      }
      cp -r ${gpuiFastSource}/crates "$cargoDepsCopy/"
      mkdir -p "$gpuiKitDir/assets" "$gpuiKitDir/base/src/dock"
      cp -r ${gpuiKitSource}/crates/assets/assets "$gpuiKitDir/assets/"
      cp ${gpuiKitSource}/crates/base/src/dock/mod.rs "$gpuiKitDir/base/src/dock/"
      cp -r ${gpuiKitSource}/themes "$cargoDepsCopy/themes"
      cp ${gpuiKitSource}/README.md "$cargoDepsCopy/README.md"
      chmod -R u+w "$cargoDepsCopy/crates" "$cargoDepsCopy/themes" "$gpuiKitDir/assets" "$gpuiKitDir/base"
    '';

    installPhase =
      ''
        runHook preInstall

        build="target/${stdenv.hostPlatform.rust.cargoShortTarget}/$cargoBuildType"
      ''
      + (
        if stdenv.hostPlatform.isDarwin
        then ''
          # The layout of packaging/macos/package-macos.sh: the executables in Contents/MacOS and the data in
          # Contents/Resources, where the OCR models are looked for inside a bundle.
          bundle="$out/Applications/ShareX.app"
          app="$bundle/Contents/MacOS"
          resources="$bundle/Contents/Resources"
        ''
        else ''
          # The layout of packaging/linux/install-linux.sh: everything in lib/sharex/app.
          app="$out/lib/sharex/app"
          resources="$app"
        ''
      )
      + ''
        mkdir -p "$app" "$resources/Licenses" "$out/bin"

        for exe in sharex sharex-trigger sharex-native-messaging-host; do
          install -Dm755 "$build/$exe" "$app/$exe"
        done
        # The executables find ONNX Runtime, and ffmpeg for recording (before PATH), next to themselves.
        ln -s ${lib.getLib onnxruntime}/lib/libonnxruntime${stdenv.hostPlatform.extensions.sharedLibrary} "$app/"
        ln -s ${lib.getExe ffmpeg'} "$app/ffmpeg"
        cp -r "$build/Models" "$resources/"
        cp -r "$build/Licenses/." "$resources/Licenses/"
        python3 scripts/third-party-notices.py --output "$resources/Licenses/ThirdPartyNotices.txt"

        # Browser extension hosts. NixOS and Home Manager pick these up through
        # programs.firefox.nativeMessagingHosts.packages and, for Chromium-based browsers on NixOS, environment.etc.
        manifest() {
          mkdir -p "$(dirname "$2")"
          sed -e '1s/^\xEF\xBB\xBF//' -e "s|\"path\": \".*\"|\"path\": \"$app/sharex-native-messaging-host\"|" \
            "crates/sharex-native-messaging-host/assets/host-manifest-$1.json" > "$2"
        }
        manifest firefox "$out/lib/mozilla/native-messaging-hosts/ShareX.json"
      ''
      + lib.optionalString stdenv.hostPlatform.isLinux ''
        for folder in etc/opt/chrome etc/chromium etc/opt/edge; do
          manifest chrome "$out/$folder/native-messaging-hosts/com.getsharex.sharex.json"
        done

        ln -s "$app/sharex" "$out/bin/sharex"
        ln -s "$app/sharex-trigger" "$out/bin/sharex-trigger"

        install -Dm644 assets/icon.png "$out/share/icons/hicolor/256x256/apps/sharex.png"

        # Exec is the absolute path: KWin matches it against the running executable before it allows ScreenShot2.
        mkdir -p "$out/share/applications"
        cat > "$out/share/applications/sharex.desktop" <<EOF
        [Desktop Entry]
        Type=Application
        Name=ShareX
        GenericName=Screenshot and upload tool
        Comment=Capture, annotate and share screenshots
        Exec=$out/bin/sharex %F
        Icon=sharex
        Terminal=false
        StartupWMClass=ShareX
        Categories=Graphics;Utility;
        Actions=Region;FullScreen;Window;
        X-KDE-DBUS-Restricted-Interfaces=org.kde.KWin.ScreenShot2

        [Desktop Action Region]
        Name=Capture region
        Exec=$out/bin/sharex -RectangleRegion

        [Desktop Action FullScreen]
        Name=Capture full screen
        Exec=$out/bin/sharex -PrintScreen

        [Desktop Action Window]
        Name=Capture active window
        Exec=$out/bin/sharex -ActiveWindow
        EOF
      ''
      + lib.optionalString stdenv.hostPlatform.isDarwin ''
        # The Info.plist the packaging script writes, with its document types and privacy prompts.
        awk '/<<PLIST$/ { inside = 1; next } /^PLIST$/ { inside = 0 } inside' packaging/macos/package-macos.sh \
          > "$bundle/Contents/Info.plist"
        substituteInPlace "$bundle/Contents/Info.plist" --replace-fail '$version' '${finalAttrs.version}'
        grep -q '<key>CFBundleExecutable</key><string>sharex</string>' "$bundle/Contents/Info.plist"

        # A single 256x256 image (ic08), as the packaging script builds it.
        python3 - assets/icon.png "$resources/ShareX.icns" <<'EOF'
        import struct, sys
        png = open(sys.argv[1], "rb").read()
        chunk = b"ic08" + struct.pack(">I", len(png) + 8) + png
        open(sys.argv[2], "wb").write(b"icns" + struct.pack(">I", len(chunk) + 8) + chunk)
        EOF

        cp crates/sharex-native-messaging-host/assets/host-manifest-{chrome,firefox}.json LICENSE.txt "$resources/"

        # Wrappers, not links: the executables look next to std::env::current_exe(), which on macOS is the path they
        # were started through.
        makeWrapper "$app/sharex" "$out/bin/sharex"
        makeWrapper "$app/sharex-trigger" "$out/bin/sharex-trigger"
      ''
      + ''
        runHook postInstall
      '';

    # dlopen finds the run time libraries through RUNPATH. No wrapper script: it would make /proc/<pid>/exe
    # differ from the desktop file's Exec, and KWin would then refuse ScreenShot2.
    postFixup = lib.optionalString stdenv.hostPlatform.isLinux ''
      for exe in sharex sharex-trigger sharex-native-messaging-host; do
        patchelf --add-rpath ${lib.makeLibraryPath runtimeLibraries} "$out/lib/sharex/app/$exe"
      done
    '';

    nativeInstallCheckInputs = [versionCheckHook];
    doInstallCheck = true;
    # The trigger client shares the app's version and prints it without starting the app.
    versionCheckProgram = "${placeholder "out"}/bin/sharex-trigger";

    passthru.updateScript = nix-update-script {};

    meta = {
      description = "Screen capture, file sharing and productivity tool";
      homepage = "https://github.com/ShareX/ShareX-Rust";
      changelog = "https://github.com/ShareX/ShareX-Rust/releases/tag/v${finalAttrs.version}";
      license = lib.licenses.gpl3Plus;
      maintainers = with lib.maintainers; [landreussi];
      mainProgram = "sharex";
      platforms = [
        "x86_64-linux"
        "aarch64-darwin"
      ];
    };
  })
