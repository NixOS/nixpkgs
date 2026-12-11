{
  stdenv,
  lib,
  fetchFromGitHub,
  meson,
  ninja,
  glib,
  gtk3,
  python3,
  wrapGAppsHook3,
  gnupg,
  file-roller,
}:

let
  pythonEnv = python3.withPackages (
    pp: with pp; [
      pygobject3
      gpg
    ]
  );
in
stdenv.mkDerivation (finalAttrs: {
  pname = "nemo-seahorse";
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

  src = fetchFromGitHub {
    owner = "linuxmint";
    repo = "nemo-extensions";
    tag = finalAttrs.version;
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

  sourceRoot = "${finalAttrs.src.name}/nemo-seahorse";

  nativeBuildInputs = [
    glib
    meson
    ninja
    wrapGAppsHook3
  ];

  buildInputs = [
    glib
    gtk3
    pythonEnv
  ];

  preFixup = ''
    gappsWrapperArgs+=(
      --prefix PATH : "${lib.makeBinPath [ file-roller ]}"
    )
  '';

  postInstall = ''
    glib-compile-schemas $out/share/glib-2.0/schemas
  '';

  meta = {
    homepage = "https://github.com/linuxmint/nemo-extensions/tree/master/nemo-seahorse";
    changelog = "https://github.com/linuxmint/nemo-extensions/blob/master/nemo-seahorse/ChangeLog";
    description = "Nemo seahorse action";
    longDescription = ''
      nemo-seahorse is a Nemo action which allows encryption and
      decryption of OpenPGP files using GnuPG.

      To use this, add nemo-seahorse directly to environment.systemPackages
      instead of overriding nemo-with-extensions.
    '';
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.linux;
    teams = [ lib.teams.cinnamon ];
  };
})
