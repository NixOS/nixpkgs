{
  lib,
  stdenv,
  fetchFromGitHub,
  gettext,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "cinnamon-translations";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "6.8.2";
=======
<<<<<<< HEAD
  version = "6.8.2";
=======
  version = "6.8.3";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "6.8.3";
=======
  version = "6.8.2";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "linuxmint";
    repo = "cinnamon-translations";
    tag = finalAttrs.version;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-i5e3OddOUrsvuSlLO4BSLjvQ4v95lfzb0Ncnmfzd7Cw=";
=======
<<<<<<< HEAD
    hash = "sha256-i5e3OddOUrsvuSlLO4BSLjvQ4v95lfzb0Ncnmfzd7Cw=";
=======
    hash = "sha256-dBfcxJ/VmKAFpQZsEQWOqUJWlS80UpwRFsoHHbJkJCU=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-dBfcxJ/VmKAFpQZsEQWOqUJWlS80UpwRFsoHHbJkJCU=";
=======
    hash = "sha256-i5e3OddOUrsvuSlLO4BSLjvQ4v95lfzb0Ncnmfzd7Cw=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  nativeBuildInputs = [
    gettext
  ];

  installPhase = ''
    mv usr $out # files get installed like so: msgfmt -o usr/share/locale/$lang/LC_MESSAGES/$dir.mo $file
  '';

  meta = {
    homepage = "https://github.com/linuxmint/cinnamon-translations";
    description = "Translations files for the Cinnamon desktop";
    license = lib.licenses.gpl2;
    platforms = lib.platforms.linux;
    teams = [ lib.teams.cinnamon ];
  };
})
