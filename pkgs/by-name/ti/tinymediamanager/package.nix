{
  alsa-lib,
  autoPatchelfHook,
  chromedriver,
  copyDesktopItems,
  deno,
  ffmpeg,
  fetchFromGitLab,
  fontconfig,
  glib,
  gtk3,
  imagemagick,
  lib,
  libmediainfo,
  libx11,
  libxext,
  libxi,
  libxrender,
  libxtst,
  libzen,
  makeDesktopItem,
  makeWrapper,
  maven,
  nix-update-script,
  pipewire,
  yt-dlp,
  zenity,
  zlib,
  stdenv,
  xz,
}:

let
  sources = {
    "x86_64-linux" = {
      arch = "amd64";
      binaryname = "tinyMediaManager";
    };
    "aarch64-linux" = {
      arch = "arm64";
      binaryname = "tinyMediaManager-arm";
    };
  };

  sysSrc =
    sources.${stdenv.hostPlatform.system}
      or (throw "Unsupported system: ${stdenv.hostPlatform.system}");
in
maven.buildMavenPackage rec {
  pname = "tinyMediaManager";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "5.3.4";

  mvnHash = "sha256-9fKSIDQ5MJAeyqzm1SM8vJ2LjPsNW8j6yJUL9U4jtZ4=";
=======
<<<<<<< HEAD
  version = "5.3.4";

  mvnHash = "sha256-9fKSIDQ5MJAeyqzm1SM8vJ2LjPsNW8j6yJUL9U4jtZ4=";
=======
  version = "5.3.6";

  mvnHash = "sha256-cVtZ5qMJ/9eaaIHWYNokwhhHBItzPwqhTdb5GhoSqqg=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "5.3.6";

  mvnHash = "sha256-cVtZ5qMJ/9eaaIHWYNokwhhHBItzPwqhTdb5GhoSqqg=";
=======
  version = "5.3.4";

  mvnHash = "sha256-9fKSIDQ5MJAeyqzm1SM8vJ2LjPsNW8j6yJUL9U4jtZ4=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitLab {
    owner = "tinyMediaManager";
    repo = "tinyMediaManager";
    tag = "tinyMediaManager-${version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-zGR8iHs6zQNV0uwWD3/fFdplwwVrz828kg+w5Un2qVA=";
=======
<<<<<<< HEAD
    hash = "sha256-zGR8iHs6zQNV0uwWD3/fFdplwwVrz828kg+w5Un2qVA=";
=======
    hash = "sha256-yGvcf9mfbAnCCbB+/U7y8fYj8MJXMx1QtGTFhv1qjO4=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-yGvcf9mfbAnCCbB+/U7y8fYj8MJXMx1QtGTFhv1qjO4=";
=======
    hash = "sha256-zGR8iHs6zQNV0uwWD3/fFdplwwVrz828kg+w5Un2qVA=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  # remove other builds from pom.xml to speed up build
  postPatch = ''
    substituteInPlace pom.xml \
      --replace-fail "<descriptor>src/assembly/windows-x64.xml</descriptor>" ""
  '';

  mvnDepsParameters = "-DskipTests -Pdist -DbuildNumber=${version} -Dmaven.buildNumber.skip=true";
  mvnParameters = "-DskipTests -Pdist -DbuildNumber=${version} -Dmaven.buildNumber.skip=true";

  nativeBuildInputs = [
    autoPatchelfHook
    copyDesktopItems
    makeWrapper
    imagemagick
    xz
  ];

  buildInputs = [
    alsa-lib
    glib
    gtk3
    libx11
    libxext
    libxi
    libxrender
    libxtst
    zlib
  ];

  strictDeps = true;
  __structuredAttrs = true;

  desktopItems = [
    (makeDesktopItem {
      name = "tinyMediaManager";
      exec = "tinyMediaManager";
      icon = "tinyMediaManager";
      comment = "A media management tool";
      desktopName = "tinyMediaManager";
      genericName = "Media Manager";
      categories = [
        "Video"
        "AudioVideo"
      ];
      terminal = false;
    })
  ];

  installPhase = ''
    runHook preInstall

    # Create destination directory
    mkdir -p $out/opt/tinyMediaManager $out/bin

    tar -xvf "dist/tinyMediaManager-${version}-GIT-linux-${sysSrc.arch}.tar.gz" -C $out/opt/tinyMediaManager --strip-components=1

    ${lib.optionalString (
      sysSrc.binaryname != "tinyMediaManager"
    ) "mv $out/opt/tinyMediaManager/${sysSrc.binaryname} $out/opt/tinyMediaManager/tinyMediaManager -n"}

    makeWrapper $out/opt/tinyMediaManager/tinyMediaManager $out/bin/tinyMediaManager \
      --prefix LD_LIBRARY_PATH : "${
        lib.makeLibraryPath [
          fontconfig
          libmediainfo
          libzen
          pipewire
        ]
      }" \
      --prefix PATH : "${
        lib.makeBinPath [
          chromedriver
          deno
          ffmpeg
          yt-dlp
          zenity
        ]
      }"

    mkdir -p $out/share/pixmaps
    ln -s $out/opt/tinyMediaManager/tmm.png $out/share/pixmaps/tinyMediaManager.png
    for size in 16 32 48 64 128; do
      mkdir -p $out/share/icons/hicolor/"$size"x"$size"/apps
      magick -background none $out/share/pixmaps/tinyMediaManager.png -resize "$size"x"$size" $out/share/icons/hicolor/"$size"x"$size"/apps/tinyMediaManager.png
    done

    # change startup settings to disable auto updates and use tools from PATH instead the shipped binaries
    substituteInPlace $out/opt/tinyMediaManager/launcher.yml \
    --replace-fail 'jvmOpts:' "jvmOpts:
      - '-Dtmm.noupdate=true'
      - '-Dtmm.useexternaltools=false'"

    runHook postInstall
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Media management tool";
    homepage = "https://www.tinymediamanager.org/";
    changelog = "https://gitlab.com/tinyMediaManager/tinyMediaManager/-/releases/tinyMediaManager-${version}#changelog";
    # the java code is open source but the binary which invokes the java code is unfree
    # maven downloads this unfree binary
    # the creator said that in the future it could be possible that building from source no longer works when he integrates stronger drm
    # redistributing isn't allowed https://gitlab.com/tinyMediaManager/tinyMediaManager/-/work_items/3333
    license =
      with lib.licenses;
      AND [
        asl20
        unfree
      ];
    maintainers = with lib.maintainers; [ gamebeaker ];
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
    mainProgram = "tinyMediaManager";
  };
}
