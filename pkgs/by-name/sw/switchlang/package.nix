{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  python3,
  qt6,
  makeWrapper,
  glib,
  dconf,
  gsettings-desktop-schemas,
  libx11,
  setxkbmap,
  nix-update-script,
  nixosTests,
}:
let
  runtimePackages = ps: [
    ps.pyqt6
    ps.marisa-trie
    ps.dbus-next
  ];
  python = python3.withPackages runtimePackages;
  testPython = python3.withPackages (ps: runtimePackages ps ++ [ ps.pytest ]);
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "switchlang";
  version = "2.0.0";

  src = fetchFromGitHub {
    owner = "Bumblebee621";
    repo = "SwitchLang";
    tag = "v${finalAttrs.version}";
    hash = "sha256-yncMPBecK8YdJ0vXLS5P5mCpB094NGXEK9ZNha8aeAY=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    makeWrapper
    qt6.wrapQtAppsHook
  ];

  buildInputs = [
    qt6.qtbase
    qt6.qtwayland
  ];

  dontWrapQtApps = true;
  dontBuild = true;

  postPatch = ''
    substituteInPlace core/desktop_x11.py \
      --replace-fail "ctypes.util.find_library('X11') or 'libX11.so.6'" "'${lib.getLib libx11}/lib/libX11.so.6'"
  '';

  doCheck = true;
  checkPhase = ''
    runHook preCheck
    export PYTHONDONTWRITEBYTECODE=1
    ${testPython}/bin/python -m pytest tests -q
    runHook postCheck
  '';

  installPhase = ''
    runHook preInstall

    app="$out/share/switchlang"
    mkdir -p "$app/data" "$out/bin" "$out/share/applications" "$out/share/pixmaps"
    cp main.py "$app/"
    cp -r core ui "$app/"
    install -m644 data/*.marisa data/*.meta.json data/collisions.json data/icon.png "$app/data/"
    install -m644 LICENSE THIRD_PARTY_LICENSES.md "$app/"
    install -m644 data/icon.png "$out/share/pixmaps/switchlang.png"
    substitute installers/linux/switchlang.desktop "$out/share/applications/switchlang.desktop" \
      --replace-fail '@EXEC@' "$out/bin/switchlang" \
      --replace-fail '@ICON@' 'switchlang'

    makeWrapper ${python}/bin/python "$out/bin/switchlang" \
      --add-flags "$app/main.py" \
      --set PYTHONPATH "$app" \
      --set PYTHONNOUSERSITE 1 \
      --set PYTHONSAFEPATH 1 \
      --set SWITCHLANG_EXECUTABLE switchlang \
      --prefix PATH : ${
        lib.makeBinPath [
          glib
          setxkbmap
        ]
      } \
      --prefix XDG_DATA_DIRS : ${gsettings-desktop-schemas}/share/gsettings-schemas/${gsettings-desktop-schemas.name} \
      --prefix GIO_EXTRA_MODULES : ${lib.getLib dconf}/lib/gio/modules \
      "''${qtWrapperArgs[@]}"

    makeWrapper ${python}/bin/python "$out/bin/switchlang-input-service" \
      --add-flags "-m core.input_service" \
      --set PYTHONPATH "$app" \
      --set PYTHONNOUSERSITE 1 \
      --set PYTHONSAFEPATH 1

    runHook postInstall
  '';

  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck
    export XDG_CONFIG_HOME="$TMPDIR/switchlang-config"
    export XDG_RUNTIME_DIR="$TMPDIR/switchlang-runtime"
    mkdir -p "$XDG_CONFIG_HOME" "$XDG_RUNTIME_DIR"
    chmod 700 "$XDG_RUNTIME_DIR"
    status=0
    env -u DISPLAY -u WAYLAND_DISPLAY -u HYPRLAND_INSTANCE_SIGNATURE \
      XDG_CURRENT_DESKTOP= QT_QPA_PLATFORM=offscreen \
      timeout 5 "$out/bin/switchlang" || status=$?
    test "$status" -eq 124
    "$out/bin/switchlang-input-service" --help >/dev/null
    runHook postInstallCheck
  '';

  passthru = {
    tests.nixos = nixosTests.switchlang;
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Real-time English/Hebrew keyboard layout auto-switcher";
    homepage = "https://github.com/Bumblebee621/SwitchLang";
    changelog = "https://github.com/Bumblebee621/SwitchLang/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ Bumblebee621 ];
    mainProgram = "switchlang";
    platforms = lib.platforms.linux;
  };
})
