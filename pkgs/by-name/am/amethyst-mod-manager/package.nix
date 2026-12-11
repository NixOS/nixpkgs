{
  lib,
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
  stdenv,
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  stdenv,
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  fetchFromGitHub,
  _7zz,
  bash,
  bubblewrap,
  cabextract,
  curl,
  ffmpeg-headless,
  fuse-overlayfs,
  glib,
  libarchive,
  me3,
  meson,
  ninja,
  nix-update-script,
  python3Packages,
  qt6,
  rustPlatform,
  sqlite,
  umu-launcher,
  util-linux,
  versionCheckHook,
  vgmstream,
  winetricks,
  xdg-utils,
  withLoot ? true,
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
  withMe3 ? !stdenv.hostPlatform.isAarch64,
  withUmu ? !stdenv.hostPlatform.isAarch64,
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  withMe3 ? !stdenv.hostPlatform.isAarch64,
  withUmu ? !stdenv.hostPlatform.isAarch64,
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "amethyst-mod-manager";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "2.6.4";
=======
<<<<<<< HEAD
  version = "2.6.4";
=======
  version = "2.6.5";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "2.6.5";
=======
  version = "2.6.4";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "ChrisDKN";
    repo = "Amethyst-Mod-Manager";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-F/W259hSzYoINXgmjQwihNuLT9+upSEljCwWVypzvB4=";
=======
<<<<<<< HEAD
    hash = "sha256-F/W259hSzYoINXgmjQwihNuLT9+upSEljCwWVypzvB4=";
=======
    hash = "sha256-lSDqMeDeZipIyacO2iGoZQbIUF0R/1hwsZuoc5YuoKg=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-lSDqMeDeZipIyacO2iGoZQbIUF0R/1hwsZuoc5YuoKg=";
=======
    hash = "sha256-F/W259hSzYoINXgmjQwihNuLT9+upSEljCwWVypzvB4=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  patches = [
    ./disable-update-notifications.diff
  ];

  postPatch = ''
    patchShebangs src/version.py

    substituteInPlace amethyst-mod-manager amethyst-mod-manager-cli \
        --replace-fail "exec python3" "exec ${python3Packages.python.interpreter}"

    # amethyst_filegraph
    install "$amethyst_filegraph"/lib/libamethyst_filegraph.so src/amethyst_filegraph.abi3.so

    # get_tools_dir
    substituteInPlace src/Utils/wine/protontricks.py \
        --replace-fail '_get_tools_dir() / "winetricks"' 'Path("${lib.getExe winetricks}")' \
        --replace-fail '_get_tools_dir() / "cabextract"' 'Path("${lib.getExe cabextract}")'

    # --nxm %u
    substituteInPlace src/Nexus/nxm_handler.py \
        --replace-fail \
            "f'{cls._quote_if_needed(exe)} {cls._quote_if_needed(script)} --nxm %u'" \
            "'amethyst-mod-manager --nxm %u'"
  '';

  nativeBuildInputs = [
    meson
    ninja
    qt6.wrapQtAppsHook
  ];

  buildInputs = [
    qt6.qtbase
  ];

  # no upstream tests; only run the version check
  nativeCheckInputs = [ versionCheckHook ];

  postFixup = ''
    makeWrapperArgs+=(
        --prefix PYTHONPATH : "$program_PYTHONPATH"
        --suffix PATH : ${lib.escapeShellArg (lib.makeBinPath finalAttrs.runtimeInputs)}
    )
    wrapQtApp $out/bin/amethyst-mod-manager "''${makeWrapperArgs[@]}"
    wrapProgram $out/bin/amethyst-mod-manager-cli "''${makeWrapperArgs[@]}"
    rm -r $out/share/metainfo
  '';

  amethyst_filegraph = rustPlatform.buildRustPackage {
    inherit (finalAttrs) src;
    pname = "amethyst-filegraph";
    version = "0.1.0";
    cargoHash = "sha256-PGyUuwwU44/0lHfHEipgi5TxGyXbdDPar/mDqHLFsgM=";
    sourceRoot = "${finalAttrs.src.name}/native/amethyst_filegraph";
    buildInputs = [
      sqlite
    ];
  };

  dependencies =
    with python3Packages;
    [
      # requirements-vendor.txt
      py7zr
      rarfile
      pillow
      lz4
      zstandard
      requests
      pyyaml
      keyring
      jeepney
      msgpack
      bsdiff4
      cryptography
      secretstorage
      certifi
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
      sentry-sdk
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
      sentry-sdk
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
      xxhash
      # base
      pyside6
    ]
    ++ lib.optional withLoot libloot;

  dontWrapQtApps = true;

  pyproject = false;

  pythonImportsCheck = [
    "cli"
    "run_qt"
  ];

  runtimeInputs = [
    _7zz
    bash
    bubblewrap # bwrap
    curl
    ffmpeg-headless
    fuse-overlayfs # non-nixos
    glib # gio, gdbus
    libarchive # bsdtar
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    me3
    umu-launcher # umu-run
    util-linux # flock, ionice, mountpoint
    vgmstream # vgmstream-cli
    xdg-utils # xdg-open, xdg-mime, xdg-settings
  ];
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
    util-linux # flock, ionice, mountpoint
    vgmstream # vgmstream-cli
    xdg-utils # xdg-open, xdg-mime, xdg-settings
  ]
  ++ lib.optional withMe3 me3
  ++ lib.optional withUmu umu-launcher; # umu-run
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    me3
    umu-launcher # umu-run
    util-linux # flock, ionice, mountpoint
    vgmstream # vgmstream-cli
    xdg-utils # xdg-open, xdg-mime, xdg-settings
  ];
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  versionCheckProgram = "${placeholder "out"}/bin/amethyst-mod-manager-cli";
  versionCheckProgramArg = "--version";

  passthru = {
    updateScript = nix-update-script {
      extraArgs = [
        "--subpackage"
        "amethyst_filegraph"
      ];
    };
  };

  meta = {
    description = "Linux native mod manager for a variety of games";
    homepage = "https://github.com/ChrisDKN/Amethyst-Mod-Manager";
    changelog = "https://github.com/ChrisDKN/Amethyst-Mod-Manager/blob/${finalAttrs.src.tag}/Changelog.txt";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [
      RoGreat
      keenanweaver
    ];
    platforms = lib.platforms.linux;
    mainProgram = "amethyst-mod-manager";
  };
})
