{
  stdenvNoCC,
  lib,
  fetchFromGitHub,
  adwaita-icon-theme,
  hicolor-icon-theme,
  mint-y-icons,
  gtk3,
}:

stdenvNoCC.mkDerivation {
  pname = "mint-l-icons";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1.8.6";
=======
<<<<<<< HEAD
  version = "1.8.6";
=======
  version = "1.8.7";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.8.7";
=======
  version = "1.8.6";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "linuxmint";
    repo = "mint-l-icons";
    # They don't really do tags, this is just a named commit.
<<<<<<< HEAD
<<<<<<< HEAD
    rev = "9d3ea71d980fc9744c85c5e5b2dcb10bedbe0fc3";
    hash = "sha256-6XbuDv/wp6JuL0eVpSbLWCtrVQWQlc137tO4wsP570M=";
=======
<<<<<<< HEAD
    rev = "9d3ea71d980fc9744c85c5e5b2dcb10bedbe0fc3";
    hash = "sha256-6XbuDv/wp6JuL0eVpSbLWCtrVQWQlc137tO4wsP570M=";
=======
    rev = "c06125642fcd2286fa3c08c8576e9c12a045a4cf";
    hash = "sha256-B8a2on5KdKJDa83Olo9co1JddglziYaEDF3T2HcVCJw=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    rev = "c06125642fcd2286fa3c08c8576e9c12a045a4cf";
    hash = "sha256-B8a2on5KdKJDa83Olo9co1JddglziYaEDF3T2HcVCJw=";
=======
    rev = "9d3ea71d980fc9744c85c5e5b2dcb10bedbe0fc3";
    hash = "sha256-6XbuDv/wp6JuL0eVpSbLWCtrVQWQlc137tO4wsP570M=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  propagatedBuildInputs = [
    adwaita-icon-theme
    hicolor-icon-theme
    mint-y-icons
  ];

  nativeBuildInputs = [
    gtk3
  ];

  dontDropIconThemeCache = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out
    mv usr/share $out

    for theme in $out/share/icons/*; do
      gtk-update-icon-cache $theme
    done

    runHook postInstall
  '';

  meta = {
    homepage = "https://github.com/linuxmint/mint-l-icons";
    description = "Mint-L icon theme";
    license = lib.licenses.gpl3Plus; # from debian/copyright
    platforms = lib.platforms.linux;
    teams = [ lib.teams.cinnamon ];
  };
}
