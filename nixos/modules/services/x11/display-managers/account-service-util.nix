{
  accountsservice,
  glib,
  gobject-introspection,
  python3,
  wrapGAppsNoGuiHook,
  lib,
}:

python3.pkgs.buildPythonApplication {
  name = "set-session";

  pyproject = false;

  src = ./set-session.py;

  dontUnpack = true;

<<<<<<< HEAD
<<<<<<< HEAD
  strictDeps = true;

=======
<<<<<<< HEAD
  strictDeps = true;

=======
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  strictDeps = true;

>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  nativeBuildInputs = [
    wrapGAppsNoGuiHook
    gobject-introspection
  ];

  buildInputs = [
    accountsservice
    glib
  ];

  propagatedBuildInputs = with python3.pkgs; [
    pygobject3
    ordered-set
  ];

  installPhase = ''
    mkdir -p $out/bin
    cp $src $out/bin/set-session
    chmod +x $out/bin/set-session
  '';

  meta = {
    teams = [ lib.teams.pantheon ];
  };
}
