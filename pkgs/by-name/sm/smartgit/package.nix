{
  lib,
  git,
  stdenv,
  fetchurl,
  makeDesktopItem,
  copyDesktopItems,
  openjdk21,
  gtk3,
  glib,
  adwaita-icon-theme,
  wrapGAppsHook3,
  libxtst,
  which,
}:
let
  jre = openjdk21;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "smartgit";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "26.2.027";
=======
<<<<<<< HEAD
  version = "26.2.027";
=======
  version = "26.2.030";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "26.2.030";
=======
  version = "26.2.027";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchurl {
    url = "https://download.smartgit.dev/smartgit/smartgit-${
      builtins.replaceStrings [ "." ] [ "_" ] finalAttrs.version
    }-no-git-linux-amd64.tar.gz";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-xabytmFLXAfJMcGnXLi7LLleyI7fR/5bpwbXjrbMFVQ=";
=======
<<<<<<< HEAD
    hash = "sha256-xabytmFLXAfJMcGnXLi7LLleyI7fR/5bpwbXjrbMFVQ=";
=======
    hash = "sha256-dEL4rzV1m7inzM7za1kmqQHlTtUsU0QMovl8nVCylvg=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-dEL4rzV1m7inzM7za1kmqQHlTtUsU0QMovl8nVCylvg=";
=======
    hash = "sha256-xabytmFLXAfJMcGnXLi7LLleyI7fR/5bpwbXjrbMFVQ=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  nativeBuildInputs = [
    wrapGAppsHook3
    copyDesktopItems
  ];

  buildInputs = [
    jre
    adwaita-icon-theme
    gtk3
  ];

  preFixup = ''
    gappsWrapperArgs+=( \
      --prefix PATH : ${
        lib.makeBinPath [
          git
          jre
          which
        ]
      } \
      --prefix LD_LIBRARY_PATH : ${
        lib.makeLibraryPath [
          gtk3
          glib
          libxtst
        ]
      } \
      --prefix SMARTGIT_JAVA_HOME : ${jre} \
    )
    # add missing shebang for start script
    sed -i $out/bin/smartgit \
      -e '1i#!/bin/bash'
  '';

  installPhase = ''
    runHook preInstall

    sed -i '/ --login/d' bin/smartgit.sh
    mkdir -pv $out/{bin,share/applications,share/icons/hicolor/scalable/apps/}
    cp -av ./{dictionaries,lib} $out/
    cp -av bin/smartgit.sh $out/bin/smartgit
    ln -sfv $out/bin/smartgit $out/bin/smartgithg

    for icon_size in 32 48 64 128 256; do
        path=$icon_size'x'$icon_size
        icon=bin/smartgit-$icon_size.png
        mkdir -p $out/share/icons/hicolor/$path/apps
        cp $icon $out/share/icons/hicolor/$path/apps/smartgit.png
    done

    cp -av bin/smartgit.svg $out/share/icons/hicolor/scalable/apps/

    runHook postInstall
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "smartgit";
      exec = "smartgit";
      comment = finalAttrs.meta.description;
      icon = "smartgit";
      desktopName = "SmartGit";
      categories = [
        "Development"
        "RevisionControl"
      ];
      mimeTypes = [
        "x-scheme-handler/git"
        "x-scheme-handler/smartgit"
        "x-scheme-handler/sourcetree"
      ];
      startupNotify = true;
      startupWMClass = "smartgit";
      keywords = [ "git" ];
    })
  ];

  meta = {
    description = "Git GUI client";
    longDescription = ''
      SmartGit is a multi-platform Git GUI client, free to use for active Open Source developers and users from academic institutions.
      Command line Git is required.
    '';
    homepage = "https://www.smartgit.dev/";
    changelog = "https://www.smartgit.dev/changelogs/changelog-${lib.versions.majorMinor finalAttrs.version}.txt";
    license = lib.licenses.unfree;
    mainProgram = "smartgit";
    platforms = [
      "aarch64-linux"
      "x86_64-linux"
    ];
    maintainers = with lib.maintainers; [
      jraygauthier
      tmssngr
    ];
  };
})
