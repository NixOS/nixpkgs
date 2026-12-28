{
  lib,
  stdenv,
  fetchFromGitHub,
  alsa-lib,
  copyDesktopItems,
  godot3-export-templates,
  godot3-headless,
  libpulseaudio,
  makeBinaryWrapper,
  makeDesktopItem,
  nix-update-script,
  udev,
  writableTmpDirAsHomeHook,
  xdg-utils,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "bdcc";
  version = "0.4.2";
  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "Alexofp";
    repo = "BDCC";
    tag = finalAttrs.version;
    hash = "sha256-4vKp2xW2fGxNjIARitROF4f9VCQhp9s+JRV8lxoLY6o=";
  };

  nativeBuildInputs = [
    copyDesktopItems
    godot3-headless
    makeBinaryWrapper
    writableTmpDirAsHomeHook
  ];

  buildPhase = ''
    runHook preBuild

    godot3-headless --path . --export-pack "Linux/X11" "$TMPDIR/bdcc.pck"
    test -s "$TMPDIR/bdcc.pck"

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    install -Dm644 "$TMPDIR/bdcc.pck" "$out/share/bdcc/bdcc.pck"
    install -Dm644 icon.png "$out/share/icons/hicolor/64x64/apps/bdcc.png"

    templates=("${godot3-export-templates}"/share/godot/templates/*/*_release)
    if (( ''${#templates[@]} != 1 )) || [[ ! -x ''${templates[0]} ]]; then
      echo "error: expected exactly one executable release template, found: ''${templates[*]}" >&2
      exit 1
    fi

    install -Dm755 "''${templates[0]}" "$out/libexec/bdcc/bdcc"

    makeWrapper "$out/libexec/bdcc/bdcc" "$out/bin/bdcc" \
      --suffix PATH : "${lib.makeBinPath [ xdg-utils ]}" \
      --add-flag --main-pack \
      --add-flag "$out/share/bdcc/bdcc.pck"

    runHook postInstall
  '';

  postFixup = ''
    # godot3-export-templates skips runtimeDependencies patching, so add dlopen'd libs to RUNPATH
    patchelf --add-rpath "${
      lib.makeLibraryPath [
        alsa-lib
        libpulseaudio
        udev
      ]
    }" "$out/libexec/bdcc/bdcc"
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "bdcc";
      desktopName = "Broken Dreams Correctional Center";
      comment = finalAttrs.meta.description;
      exec = "bdcc";
      icon = "bdcc";
      categories = [
        "Game"
        "RolePlaying"
      ];
      terminal = false;
    })
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Text-based RPG set in a space prison with adult themes";
    homepage = "https://github.com/Alexofp/BDCC";
    changelog = "https://github.com/Alexofp/BDCC/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ irgendeinwer ];
    mainProgram = "bdcc";
    platforms = godot3-export-templates.meta.platforms;
  };
})
