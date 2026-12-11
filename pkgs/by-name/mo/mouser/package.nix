{
  lib,
  stdenv,
  fetchFromGitHub,
  python3Packages,
  qt6,
  copyDesktopItems,
  makeDesktopItem,
  nix-update-script,
  xdotool,
  kdotool,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "mouser";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "3.7.3";
=======
<<<<<<< HEAD
  version = "3.7.3";
=======
  version = "3.7.4";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "3.7.4";
=======
  version = "3.7.3";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = false;

  src = fetchFromGitHub {
    owner = "TomBadash";
    repo = "Mouser";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-eAbaT9Q/dwmd++CXLjnWso8s7FGYKvbm+ja9MmRGq7A=";
=======
<<<<<<< HEAD
    hash = "sha256-eAbaT9Q/dwmd++CXLjnWso8s7FGYKvbm+ja9MmRGq7A=";
=======
    hash = "sha256-3ZbUYzqBHMvS4+2RvwRH4RqHKucwKLP2f954WaZAYGc=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-3ZbUYzqBHMvS4+2RvwRH4RqHKucwKLP2f954WaZAYGc=";
=======
    hash = "sha256-eAbaT9Q/dwmd++CXLjnWso8s7FGYKvbm+ja9MmRGq7A=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  nativeBuildInputs = [
    qt6.wrapQtAppsHook
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    copyDesktopItems
  ];

  # pyside6 does not bundle Qt's QML modules or plugins the way the PyPI
  # wheel does, so the QtQuick imports and the SVG image/icon plugins must be
  # provided here for wrapQtAppsHook to pick up.
  buildInputs = [
    qt6.qtbase
    qt6.qtdeclarative
    qt6.qtsvg
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    qt6.qtwayland
  ];

  dependencies =
    (with python3Packages; [
      pyside6
      hidapi
      pillow
    ])
    ++ lib.optionals stdenv.hostPlatform.isLinux (
      with python3Packages;
      [
        evdev
      ]
    )
    ++ lib.optionals stdenv.hostPlatform.isDarwin (
      with python3Packages;
      [
        pyobjc-core
        pyobjc-framework-Cocoa
        pyobjc-framework-Quartz
      ]
    );

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/mouser
    cp -r main_qml.py core ui images $out/share/mouser/
  ''
  + lib.optionalString stdenv.hostPlatform.isLinux ''
    install -Dm644 images/logo_icon.png $out/share/pixmaps/mouser.png
    install -Dm444 packaging/linux/69-mouser-logitech.rules \
      -t $out/lib/udev/rules.d
  ''
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    appBundle="$out/Applications/Mouser.app"
    mkdir -p "$appBundle/Contents/MacOS" "$appBundle/Contents/Resources"
    install -Dm644 images/AppIcon.icns "$appBundle/Contents/Resources/AppIcon.icns"

    cat > "$appBundle/Contents/Info.plist" <<'EOF'
    <?xml version="1.0" encoding="UTF-8"?>
    <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
    <plist version="1.0">
    <dict>
      <key>CFBundleName</key><string>Mouser</string>
      <key>CFBundleDisplayName</key><string>Mouser</string>
      <key>CFBundleExecutable</key><string>Mouser</string>
      <key>CFBundleIdentifier</key><string>io.github.tombadash.mouser</string>
      <key>CFBundleIconFile</key><string>AppIcon</string>
      <key>CFBundleShortVersionString</key><string>${finalAttrs.version}</string>
      <key>CFBundleVersion</key><string>${finalAttrs.version}</string>
      <key>CFBundlePackageType</key><string>APPL</string>
      <key>NSHighResolutionCapable</key><true/>
      <key>LSUIElement</key><true/>
      <key>LSMinimumSystemVersion</key><string>12.0</string>
    </dict>
    </plist>
    EOF
  ''
  + ''
    runHook postInstall
  '';

  # The wrapper is created manually below; there is no binary for the hook to wrap.
  dontWrapQtApps = true;

  postFixup = ''
    makeQtWrapper ${python3Packages.python.interpreter} $out/bin/mouser \
      --prefix PYTHONPATH : "$PYTHONPATH" \
  ''
  + lib.optionalString stdenv.hostPlatform.isLinux ''
    --prefix PATH : "${
      lib.makeBinPath [
        xdotool
        kdotool
      ]
    }" \
  ''
  + ''
    --add-flags "$out/share/mouser/main_qml.py"
  ''
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    makeWrapper $out/bin/mouser $out/Applications/Mouser.app/Contents/MacOS/Mouser
  '';

  desktopItems = lib.optionals stdenv.hostPlatform.isLinux [
    (makeDesktopItem {
      name = "mouser";
      desktopName = "Mouser";
      comment = "Logitech mouse remapper";
      exec = "mouser";
      icon = "mouser";
      terminal = false;
      categories = [
        "Settings"
        "Utility"
      ];
      keywords = [
        "mouse"
        "logitech"
        "buttons"
        "remap"
      ];
      startupWMClass = "Mouser";
    })
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Lightweight local alternative to Logitech Options+ for remapping HID++ mice";
    longDescription = ''
      Mouser is a fully-local, open-source alternative to Logitech Options+ for
      remapping Logitech HID++ mice (MX Master / MX Anywhere families and other
      Logitech devices). It supports per-application profiles, DPI / Smart Shift
      control, scroll direction inversion, and gesture-button swipes.

      On NixOS, add the package to `services.udev.packages` so the bundled
      `69-mouser-logitech.rules` is loaded and the active local session can access
      `/dev/hidraw*`, `/dev/input/event*`, and `/dev/uinput` without root.
    '';
    homepage = "https://github.com/TomBadash/Mouser";
    changelog = "https://github.com/TomBadash/Mouser/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    mainProgram = "mouser";
    maintainers = with lib.maintainers; [ imcvampire ];
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
})
