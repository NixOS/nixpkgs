{
  stdenvNoCC,
  lib,
  fetchFromGitHub,
  gettext,
  python3,
}:

stdenvNoCC.mkDerivation {
  pname = "folder-color-switcher";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1.7.2";
=======
<<<<<<< HEAD
  version = "1.7.2";
=======
  version = "1.7.3";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.7.3";
=======
  version = "1.7.2";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "linuxmint";
    repo = "folder-color-switcher";
    # They don't really do tags, this is just a named commit.
<<<<<<< HEAD
<<<<<<< HEAD
    rev = "7cd1a730c8c5df4a901eb2e4549d4e35c5e04b7d";
    hash = "sha256-oybIWSbp/7VZVJFrHMoDg5IPTMrY383xy0HKilp7q2o=";
=======
<<<<<<< HEAD
    rev = "7cd1a730c8c5df4a901eb2e4549d4e35c5e04b7d";
    hash = "sha256-oybIWSbp/7VZVJFrHMoDg5IPTMrY383xy0HKilp7q2o=";
=======
    rev = "22cbc6745fe2ade342475d7a0c29a75c7760e8ef";
    hash = "sha256-BZL2WtR9yXa9hBKWGOWZVc1s2qDmlQQuvGjBfLyGNYU=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    rev = "22cbc6745fe2ade342475d7a0c29a75c7760e8ef";
    hash = "sha256-BZL2WtR9yXa9hBKWGOWZVc1s2qDmlQQuvGjBfLyGNYU=";
=======
    rev = "7cd1a730c8c5df4a901eb2e4549d4e35c5e04b7d";
    hash = "sha256-oybIWSbp/7VZVJFrHMoDg5IPTMrY383xy0HKilp7q2o=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  nativeBuildInputs = [
    gettext
    python3.pkgs.wrapPython
  ];

  postPatch = ''
    substituteInPlace usr/share/nemo-python/extensions/nemo-folder-color-switcher.py \
      --replace "/usr/share/locale" "$out/share/locale" \
      --replace "/usr/share/folder-color-switcher/colors.d" "/run/current-system/sw/share/folder-color-switcher/colors.d" \
      --replace "/usr/share/folder-color-switcher/color.svg" "$out/share/folder-color-switcher/color.svg"

    substituteInPlace usr/share/caja-python/extensions/caja-folder-color-switcher.py \
      --replace "/usr/share/folder-color-switcher/colors.d" "/run/current-system/sw/share/folder-color-switcher/colors.d"
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out
    mv usr/share $out

    runHook postInstall
  '';

  # For Gdk.cairo_surface_create_from_pixbuf()
  # TypeError: Couldn't find foreign struct converter for 'cairo.Surface'
  passthru.nemoPythonExtensionDeps = [ python3.pkgs.pycairo ];

  meta = {
    homepage = "https://github.com/linuxmint/folder-color-switcher";
    description = "Change folder colors for Nemo and Caja";
    license = lib.licenses.gpl3Only;
    platforms = lib.platforms.linux;
    teams = [ lib.teams.cinnamon ];
  };
}
