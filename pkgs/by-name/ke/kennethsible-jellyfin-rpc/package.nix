{
  lib,
  stdenv,
  python3Packages,
  fetchFromGitHub,
  qt6,
  copyDesktopItems,
  makeDesktopItem,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "kennethsible-jellyfin-rpc";
  version = "1.15.1";
  pyproject = true;

  structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "kennethsible";
    repo = "jellyfin-rpc";
    tag = "v${finalAttrs.version}";
    hash = "sha256-M1J6uQ+2PvsO1a53GoKYZ3oxiYI8n4LbmS5Tx8PSO1A=";
  };

  build-system = with python3Packages; [ hatchling ];

  nativeBuildInputs = [
    qt6.wrapQtAppsHook
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ copyDesktopItems ];

  buildInputs = [
    qt6.qtbase
    qt6.qtsvg
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ qt6.qtwayland ];

  dependencies = with python3Packages; [
    aiohttp
    aiohttp-client-cache
    certifi
    pycountry
    pypresence
    requests

    pyside6
  ];

  pythonRelaxDeps = [
    "aiohttp"
    "aiohttp-client-cache"
    "certifi"
    "pypresence"
  ];

  # Qt wrapping is done by the Python wrapper instead
  dontWrapQtApps = true;

  preFixup = ''
    makeWrapperArgs+=("''${qtWrapperArgs[@]}")
  '';

  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail 'hatchling>=1.33.0' 'hatchling'

    # Look for resources inside the package, not two directories above it
    substituteInPlace src/jellyfin_rpc/app.py \
      --replace-fail "os.path.abspath(os.path.join(script_dir, '..', '..'))" 'script_dir'

    cat >> pyproject.toml <<'EOF'

    [project.gui-scripts]
    jellyfin-rpc-gui = "jellyfin_rpc.app:main"
    EOF
  '';

  postInstall = ''
    dest=$out/${python3Packages.python.sitePackages}/jellyfin_rpc
    mkdir -p $dest/images
    cp -r images/icons images/assets $dest/images/
    install -Dm644 -t $dest jellyfin_rpc.ini

    install -Dm644 images/docs/icon_512x512.png \
      $out/share/icons/hicolor/512x512/apps/jellyfin-rpc.png
  '';

  desktopItems = lib.optionals stdenv.hostPlatform.isLinux [
    (makeDesktopItem {
      name = "jellyfin-rpc";
      exec = "jellyfin-rpc-gui";
      icon = "jellyfin-rpc";
      comment = "Discord Rich Presence client for Jellyfin";
      desktopName = "Jellyfin RPC";
      categories = [
        "Utility"
        "Network"
      ];
    })
  ];

  pythonImportsCheck = [ "jellyfin_rpc" ];

  meta = {
    description = "Discord RPC for Jellyfin that displays what you're watching or listening to";
    homepage = "https://github.com/kennethsible/jellyfin-rpc";
    changelog = "https://github.com/kennethsible/jellyfin-rpc/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    mainProgram = "jellyfin-rpc";
    maintainers = with lib.maintainers; [ _2hexed ];
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
})
