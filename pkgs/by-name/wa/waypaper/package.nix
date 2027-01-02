{
  lib,
  python3Packages,
  fetchFromGitHub,
  gobject-introspection,
  wrapGAppsHook3,
  killall,
  socat,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "waypaper";
  version = "2.9";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "anufrievroman";
    repo = "waypaper";
    tag = finalAttrs.version;
    hash = "sha256-WrtbA1V+JBimr+VR0rOf/FFT6tzUXCvV8Ut8O1M2ElQ=";
  };

  postPatch = ''
    substituteInPlace waypaper/app.py waypaper/__main__.py \
      --replace-fail 'sys.executable, "-m", "waypaper.waypaperd"' "\"$out/bin/waypaperd\""
    substituteInPlace waypaper/waypaperd.py \
      --replace-fail 'sys.executable, "-m", "waypaper"' "\"$out/bin/waypaper\""
  '';

  nativeBuildInputs = [
    gobject-introspection
    wrapGAppsHook3
  ];

  build-system = with python3Packages; [ setuptools ];

  dependencies = with python3Packages; [
    imageio
    imageio-ffmpeg
    pillow
    platformdirs
    pygobject3
    screeninfo
  ];

  propagatedBuildInputs = [
    killall
    socat
  ];

  # has no tests
  doCheck = false;

  dontWrapGApps = true;

  preFixup = ''
    makeWrapperArgs+=("''${gappsWrapperArgs[@]}")
  '';

  meta = {
    changelog = "https://github.com/anufrievroman/waypaper/releases/tag/${finalAttrs.version}";
    description = "GUI wallpaper setter for Wayland-based window managers";
    mainProgram = "waypaper";
    longDescription = ''
      GUI wallpaper setter for Wayland-based window managers that works as a frontend for popular backends like swaybg and swww.

      If wallpaper does not change, make sure that swaybg or swww is installed.
    '';
    homepage = "https://github.com/anufrievroman/waypaper";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [
      prince213
      totalchaos
      AshamedConsequence
    ];
    platforms = lib.platforms.linux;
  };
})
