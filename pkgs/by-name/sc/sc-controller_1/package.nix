{
  lib,
  python3Packages,
  fetchFromGitHub,
  nix-update-script,
  wrapGAppsHook4,
  gettext,
  gtk4,
  gobject-introspection,
  librsvg,
  bluez,
  linuxHeaders,
  libx11,
  libxext,
  libxfixes,
  libusb1,
  udev,
  udevCheckHook,
  gtk4-layer-shell,
  xinput,
  zlib,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "sc-controller";
  version = "1.1.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "C0rn3j";
    repo = "sc-controller";
    tag = "v${finalAttrs.version}";
    hash = "sha256-DmmjUV1GFVPjZtjc025NjYEedD2OBXJTD09HDArVs7s=";
  };

  env.SETUPTOOLS_SCM_PRETEND_VERSION = finalAttrs.version;

  build-system = with python3Packages; [
    setuptools
    setuptools-scm
  ];

  nativeBuildInputs = [
    wrapGAppsHook4
    gettext
    gobject-introspection
    udevCheckHook
  ];

  buildInputs = [
    gtk4
    gtk4-layer-shell
    librsvg
    zlib
  ];

  dependencies =
    with python3Packages;
    [
      evdev
      pycairo
      pygobject3
      pylibacl
      vdf
      ioctl-opt
    ]
    ++ [
      python3Packages.libusb1
    ];

  nativeCheckInputs = [
    python3Packages.pytestCheckHook
  ];

  postPatch = ''
    substituteInPlace scc/paths.py --replace-fail sys.prefix "'$out'"
    substituteInPlace scc/i18n.py --replace-fail 'Path(sys.prefix)' "Path('$out')"
    substituteInPlace scc/uinput.py --replace-fail /usr/include ${linuxHeaders}/include
    substituteInPlace scc/device_monitor.py --replace-fail 'find_library("bluetooth")' "'libbluetooth.so.3'"
  '';

  env.LD_LIBRARY_PATH = lib.makeLibraryPath [
    gtk4-layer-shell
    libx11
    libxext
    libxfixes
    libusb1
    udev
    bluez
  ];

  dontWrapGApps = true;

  preFixup = ''
    makeWrapperArgs+=(
      "''${gappsWrapperArgs[@]}"
      --prefix LD_LIBRARY_PATH : "$LD_LIBRARY_PATH"
      # scc finds its own programs and xinput through PATH
      --prefix PATH : "$out/bin:${lib.makeBinPath [ xinput ]}"
    )
  '';

  preCheck = ''
    # Fix for tests not finding native libraries
    ln -s $out/${python3Packages.python.sitePackages}/*.so -t .
  '';

  doInstallCheck = true;

  # Python project is called sccontroller
  dontCheckPythonMetadata = true;

  # Ignore upstream's automatic pre-releases
  passthru.updateScript = nix-update-script { extraArgs = [ "--version-regex=^v(1\\.[0-9.]+)$" ]; };

  meta = {
    homepage = "https://github.com/C0rn3j/sc-controller";
    # donations: https://www.patreon.com/kozec
    description = "User-mode driver and GUI for Steam Controller and other controllers";
    license = lib.licenses.gpl2Only;
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [
      iedame
      rnhmjoj
    ];
  };
})
