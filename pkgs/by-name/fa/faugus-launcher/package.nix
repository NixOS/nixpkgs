{
  lib,
  fetchFromGitHub,
  coreutils,
  gamemode,
  gawk,
  glib-networking,
  gnugrep,
  gobject-introspection,
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
  gogdl,
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  gogdl,
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  gst_all_1,
  icoextract,
  legendary-gl,
  libadwaita,
  libgudev,
  libmanette,
  lsfg-vk,
  meson,
  ninja,
  nix-update-script,
  pciutils,
  python3Packages,
  umu-launcher,
  webkitgtk_6_0,
  wrapGAppsHook4,
  xdg-utils,
  lsfgSupport ? false,
  withGameMode ? true,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "faugus-launcher";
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
    owner = "Faugus";
    repo = "faugus-launcher";
    tag = finalAttrs.version;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-3f62pHgV1rVjQs5fldXgAFg2I46Y1lMtlACh2v/MXEU=";
=======
<<<<<<< HEAD
    hash = "sha256-3f62pHgV1rVjQs5fldXgAFg2I46Y1lMtlACh2v/MXEU=";
=======
    hash = "sha256-KBe8JXKuhn5jMlKEDnZgvWcZXdnxgx2k+pIwcDdQDRw=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-KBe8JXKuhn5jMlKEDnZgvWcZXdnxgx2k+pIwcDdQDRw=";
=======
    hash = "sha256-3f62pHgV1rVjQs5fldXgAFg2I46Y1lMtlACh2v/MXEU=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  postPatch = ''
    substituteInPlace faugus-launcher \
      --replace-fail "/usr/bin/python3" "${python3Packages.python.interpreter}"

    substituteInPlace faugus/path_manager.py \
      --replace-fail "PathManager.user_data('faugus-launcher/umu-run')" "'${lib.getExe umu-launcher}'" \
<<<<<<< HEAD
<<<<<<< HEAD
      --replace-fail "PathManager.user_data('faugus-launcher/legendary')" "'${lib.getExe legendary-gl}'"
=======
<<<<<<< HEAD
      --replace-fail "PathManager.user_data('faugus-launcher/legendary')" "'${lib.getExe legendary-gl}'"
=======
      --replace-fail "PathManager.user_data('faugus-launcher/legendary')" "'${lib.getExe legendary-gl}'" \
      --replace-fail "PathManager.user_data('faugus-launcher/gogdl')" "'${lib.getExe gogdl}'"
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
      --replace-fail "PathManager.user_data('faugus-launcher/legendary')" "'${lib.getExe legendary-gl}'" \
      --replace-fail "PathManager.user_data('faugus-launcher/gogdl')" "'${lib.getExe gogdl}'"
=======
      --replace-fail "PathManager.user_data('faugus-launcher/legendary')" "'${lib.getExe legendary-gl}'"
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  ''
  + lib.optionalString lsfgSupport ''
    substituteInPlace faugus/path_manager.py \
      --replace-fail "/usr/lib/liblsfg-vk-layer.so" "${lib.getLib lsfg-vk}/lib/liblsfg-vk-layer.so"
  '';

  nativeBuildInputs = [
    gobject-introspection
    meson
    ninja
    wrapGAppsHook4
  ];

  buildInputs = [
    glib-networking
    libadwaita
    libmanette
    libgudev
    webkitgtk_6_0
  ]
  ++ (with gst_all_1; [
    gst-plugins-base
    gst-plugins-good
    gstreamer
  ]);

  # has no tests
  doCheck = false;

  postFixup = ''
    gappsWrapperArgs+=(
      --prefix PYTHONPATH : "$program_PYTHONPATH"
      ${lib.optionalString withGameMode ''
        --prefix LD_PRELOAD : libgamemode.so
        --prefix LD_LIBRARY_PATH : "${lib.getLib gamemode}/lib"
      ''}
      --suffix PATH : ${lib.escapeShellArg (lib.makeBinPath finalAttrs.runtimeInputs)}
    )
    wrapGApp $out/bin/faugus-launcher
  '';

  dependencies = with python3Packages; [
    pefile
    pillow
    psutil
    pygobject3
    requests
    vdf
  ];

  dontWrapGApps = true;
  pyproject = false;
  pythonImportsCheck = [ "faugus" ];

  runtimeInputs = [
    coreutils
    gawk
    gnugrep
    icoextract
    pciutils
    umu-launcher
    xdg-utils
  ]
  ++ lib.optional withGameMode gamemode;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Simple and lightweight app for running Windows games using UMU-Launcher";
    homepage = "https://github.com/Faugus/faugus-launcher";
    changelog = "https://github.com/Faugus/faugus-launcher/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      RoGreat
      keenanweaver
    ];
    platforms = lib.platforms.linux;
    mainProgram = "faugus-launcher";
  };
})
