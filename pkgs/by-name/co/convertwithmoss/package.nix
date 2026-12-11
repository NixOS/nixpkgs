{
  maven,
  lib,
  fetchFromGitHub,
  jdk25,
  makeWrapper,
  wrapGAppsHook3,
  glib,
  gtk3,
  libxxf86vm,
  libxtst,
  libGL,
  nix-update-script,
}:
maven.buildMavenPackage rec {
  pname = "convertwithmoss";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "20.3.0";
=======
<<<<<<< HEAD
  version = "20.3.0";
=======
  version = "21.0.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "21.0.0";
=======
  version = "20.3.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "git-moss";
    repo = "ConvertWithMoss";
    tag = version;
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-aPHFxpmCA7SuJhaMKHzx3KotgfCOUd9VJii12wuN8ew=";
  };

  mvnHash = "sha256-oXvTOd5/OmCEICglPkY4NLX/TI18L9PC9SXoEr08ueM=";
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-HfZSE5scIdzF0rIUaNpo+o2zTQCgEHisLv95pz/kLsU=";
  };

  mvnHash = "sha256-Qo6bww4ZzqmntMQDo2jJGnGZ9pfvjq48Yv7phi3TCCs=";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    hash = "sha256-aPHFxpmCA7SuJhaMKHzx3KotgfCOUd9VJii12wuN8ew=";
  };

  mvnHash = "sha256-oXvTOd5/OmCEICglPkY4NLX/TI18L9PC9SXoEr08ueM=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  mvnJdk = jdk25;

  # date 1980-01-01T00:00:00Z is not within the valid range 1980-01-01T00:00:02Z to 2099-12-31T23:59:59Z
  mvnParameters = "-Dproject.build.outputTimestamp=1980-01-01T00:00:02Z";

  nativeBuildInputs = [
    makeWrapper
    wrapGAppsHook3
  ];

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/convertwithmoss
    install -Dm644 target/lib/* $out/share/convertwithmoss

    mkdir -p $out/share/{applications,metainfo}
    install -Dm644 linux/de.mossgrabers.ConvertWithMoss.desktop $out/share/applications
    install -Dm644 linux/de.mossgrabers.ConvertWithMoss.appdata.xml $out/share/metainfo
    install -Dm644 icons/convertwithmoss.png $out/share/icons/convertwithmoss.png

    runHook postInstall
  '';

  dontWrapGApps = true;

  preFixup = ''
    makeWrapper ${jdk25}/bin/java $out/bin/convertwithmoss \
      "''${gappsWrapperArgs[@]}" \
      --prefix LD_LIBRARY_PATH : ${
        lib.makeLibraryPath [
          glib
          gtk3
          libxxf86vm
          libxtst
          libGL
        ]
      } \
      --add-flags "-jar $out/share/convertwithmoss/convertwithmoss-${version}.jar"
  '';

  passthru.updateScript = nix-update-script { };

  __structuredAttrs = true;
  strictDeps = true;

  meta = {
    description = "Free multi-sampler converter";
    longDescription = ''
      Converts multisamples from a source format (WAV, multisample, KMP, wavestate, NKI, SFZ, SoundFont 2) to a different destination format.
    '';
    homepage = "https://www.mossgrabers.de/Software/ConvertWithMoss/ConvertWithMoss.html";
    platforms = lib.systems.inspect.patternLogicalAnd lib.systems.inspect.patterns.isLinux lib.systems.inspect.patterns.isx86_64;
    license = [ lib.licenses.lgpl3Plus ];
    maintainers = [ lib.maintainers.mrtnvgr ];
    mainProgram = "convertwithmoss";
  };
}
