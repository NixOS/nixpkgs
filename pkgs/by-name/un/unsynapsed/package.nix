{
  lib,
  fetchFromGitHub,
  rustPlatform,
  nix-update-script,
  pkg-config,
  copyDesktopItems,
  makeDesktopItem,
  libGL,
  libxkbcommon,
  wayland,
  libx11,
  libxcursor,
  libxi,
  libxrandr,
  libxrender,
  libxcb,
  pipewire,
  sqlite,
  runCommand,
  udevCheckHook,
  writableTmpDirAsHomeHook,
}:

let
  runtimeLibs = [
    libGL
    libxkbcommon
    wayland
    libx11
    libxcursor
    libxi
    libxrandr
    libxrender
    libxcb
    pipewire
  ];
  runtimeLibPath = lib.makeLibraryPath runtimeLibs;
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "unsynapsed";
  version = "0.7.1";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "remesis";
    repo = "UnSynapsed";
    tag = "v${finalAttrs.version}";
    hash = "sha256-u/Oc2Hy1IzhqZbzWu9yJSZUUAEv/gpNKP9ejTAw1Dxo=";
  };

  cargoHash = "sha256-SCFbUU8TQCidVTN/Y4aefiu4dUsQf+/RodNCu5FeEm0=";

  nativeBuildInputs = [
    pkg-config
    copyDesktopItems
  ];

  # Most of these are loaded with dlopen at runtime, so they need an explicit
  # RPATH in addition to being present in the closure.
  buildInputs = runtimeLibs ++ [ sqlite ];

  # NOTE: This validates real runtime linking
  preCheck = ''
    export LD_LIBRARY_PATH=${runtimeLibPath}''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}
  '';

  nativeCheckInputs = [ writableTmpDirAsHomeHook ];

  postInstall = ''
    install -Dm644 LICENSE $out/share/licenses/${finalAttrs.pname}/LICENSE
    install -Dm644 assets/sidewinder.png $out/share/icons/hicolor/256x256/apps/unsynapsed.png

    mkdir -p $out/lib/udev/rules.d
    install -m644 devices/*-unsynapsed-*.rules $out/lib/udev/rules.d/

    docdir=$out/share/doc/${finalAttrs.pname}
    for file in \
      README.md \
      CONTRIBUTING.md \
      assets/unicode-license.txt \
      assets/languages/flags/LICENSE.md \
      assets/languages/fonts/OFL.txt \
      assets/devices/README.md \
      assets/audio/README.md \
      integrations/wayland/README.md
    do
      install -Dm644 "$file" "$docdir/$file"
    done
    cp -r docs "$docdir/"
    mkdir -p "$docdir/devices"
    install -m644 devices/*-unsynapsed-*.rules "$docdir/devices/"
  '';

  postFixup = ''
    patchelf $out/bin/UnSynapsed --add-rpath ${runtimeLibPath}
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ udevCheckHook ];

  desktopItems = [
    (makeDesktopItem {
      # NOTE: Wayland clients expect the APP_ID match the name of the desktop file.
      name = "io.github.remesis.UnSynapsed";
      desktopName = "UnSynapsed";

      comment = finalAttrs.meta.description;
      exec = finalAttrs.meta.mainProgram;

      icon = "unsynapsed";
      categories = [
        "Settings"
        "HardwareSettings"
      ];
      terminal = false;
    })
  ];

  passthru = {
    updateScript = nix-update-script { };
    tests.catalog = runCommand "${finalAttrs.pname}-catalog-test" { } ''
      export HOME=$TMPDIR
      ${finalAttrs.finalPackage}/bin/UnSynapsed --catalog > $out
      test -s $out
    '';
  };

  meta = {
    description = "Offline control panel for Razer devices";
    homepage = "https://github.com/remesis/UnSynapsed";
    changelog = "https://github.com/remesis/UnSynapsed/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ Dietr1ch ];
    mainProgram = "UnSynapsed";
    platforms = lib.platforms.linux;
  };
})
