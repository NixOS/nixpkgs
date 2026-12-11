{
  python3,
  lib,
  fetchFromGitHub,
  cinnamon-translations,
}:

python3.pkgs.buildPythonApplication (finalAttrs: {
  pname = "nemo-emblems";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "6.8.1";
=======
<<<<<<< HEAD
  version = "6.8.1";
=======
  version = "6.8.2";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "6.8.2";
=======
  version = "6.8.1";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = true;

  # nixpkgs-update: no auto update
  src = fetchFromGitHub {
    owner = "linuxmint";
    repo = "nemo-extensions";
    rev = finalAttrs.version;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-IDhgOwO4gCC/Wfi++qac7XDFW1qFdHvhOIWXraGojWg=";
=======
<<<<<<< HEAD
    hash = "sha256-IDhgOwO4gCC/Wfi++qac7XDFW1qFdHvhOIWXraGojWg=";
=======
    hash = "sha256-CZwBv+YaYnGZU9uvyOQsXUuoW+D/KQjbLTPBh29b5UQ=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-CZwBv+YaYnGZU9uvyOQsXUuoW+D/KQjbLTPBh29b5UQ=";
=======
    hash = "sha256-IDhgOwO4gCC/Wfi++qac7XDFW1qFdHvhOIWXraGojWg=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  sourceRoot = "${finalAttrs.src.name}/nemo-emblems";

  postPatch = ''
    substituteInPlace setup.py \
      --replace-fail "/usr/share" "share"

    substituteInPlace nemo-extension/nemo-emblems.py \
      --replace-fail "/usr/share/locale" "${cinnamon-translations}/share/locale"
  '';

  build-system = with python3.pkgs; [ setuptools ];

  meta = {
    homepage = "https://github.com/linuxmint/nemo-extensions/tree/master/nemo-emblems";
    description = "Change a folder or file emblem in Nemo";
    longDescription = ''
      Nemo extension that allows you to change folder or file emblems.
      When adding this to nemo-with-extensions you also need to add nemo-python.
    '';
    license = lib.licenses.gpl3Only;
    platforms = lib.platforms.linux;
    teams = [ lib.teams.cinnamon ];
  };
})
