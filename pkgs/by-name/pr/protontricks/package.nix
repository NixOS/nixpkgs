{
  lib,
  stdenv,
  python3Packages,
  fetchFromGitHub,
  replaceVars,
  writeShellScript,
  steam,
  winetricks,
  yad,
  nix-update-script,
  extraCompatPaths ? "",
}:

let
  steam-run =
    (steam.override {
      extraLibraries =
        p: with p; [
          # Fixes installing vcrun2022
          # https://github.com/Matoking/protontricks/issues/461
          freetype
        ];
    }).run-free;

  winetricks' = winetricks.overrideAttrs (attrs: {
    patches = (attrs.patches or [ ]) ++ [
      # Ignore expected popups for steam wine prefix (but still log to stderr)
      ./ignore-expected-popups.patch
    ];
  });
in
python3Packages.buildPythonApplication (finalAttrs: {
  pname = "protontricks";
  version = "1.15.2";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "Matoking";
    repo = "protontricks";
    tag = finalAttrs.version;
    hash = "sha256-2QGNnKXQtcbW1/WBrfdHBGn8+mjNUem9EePzNo29MMo=";
  };

  patches = [
    # Use steam-run to run Proton binaries
    (replaceVars ./steam-run.patch {
      steamRun = lib.getExe steam-run;
      bash = writeShellScript "steam-run-bash" ''
        exec ${lib.getExe steam-run} bash "$@"
      '';
    })

    # Revert vendored vdf since our vdf includes `appinfo.vdf` v29 support
    # See https://github.com/Matoking/protontricks/commit/4198b7ea82369a91e3084d6e185f9b370f78eaec
    ./revert-vendored-vdf.patch
  ];

  # Contents of vendored vdf are removed manually to reduce the size of the revert patch
  postPatch = ''
    rm -rf src/protontricks/_vdf
  '';

  build-system = with python3Packages; [ setuptools-scm ];

  dependencies = with python3Packages; [
    vdf
    pillow
  ];

  makeWrapperArgs = [
    "--prefix"
    "PATH"
    ":"
    (lib.makeBinPath [
      winetricks'
      yad
    ])

    # Steam Runtime does not work outside of steam-run, so don't use it
    "--set"
    "STEAM_RUNTIME"
    "0"
  ]
  ++ lib.optionals (extraCompatPaths != "") [
    "--set"
    "STEAM_EXTRA_COMPAT_TOOLS_PATHS"
    extraCompatPaths
  ];

  nativeCheckInputs = with python3Packages; [ pytestCheckHook ];

  # From 1.6.0 release notes (https://github.com/Matoking/protontricks/releases/tag/1.6.0):
  # In most cases the script is unnecessary and should be removed as part of the packaging process.
  postInstall = ''
    rm "$out/bin/protontricks-desktop-install"
  '';

  disabledTests = [
    # Executes ldconfig via steam-run, which relies on bubblewrap.
    # bubblewrap requires unprivileged user namespaces, which means this fails in some environments
    # with hardened kernels or restrictive distros, such as GitHub Actions (Ubuntu 24.04).
    "test_get_runtime_library_paths"
  ]
  ++ lib.optionals stdenv.hostPlatform.isAarch64 [ "test_find_compat_tool_not_arm64" ];

  pythonImportsCheck = [ "protontricks" ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Simple wrapper for running Winetricks commands for Proton-enabled games";
    homepage = "https://github.com/Matoking/protontricks";
    changelog = "https://github.com/Matoking/protontricks/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ kira-bruneau ];
    platforms = lib.platforms.linux;
  };
})
