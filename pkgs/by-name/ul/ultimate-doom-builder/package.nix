{
  stdenv,
  lib,
  fetchFromGitHub,
  makeWrapper,
  msbuild,
  mono,
  libGL,
  libpng,
  libx11,
  libxfixes,
  llvmPackages,
  makeDesktopItem,
  copyDesktopItems,
  nix-update-script,
  autoPatchelfHook,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "ultimate-doom-builder";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "4348";
=======
<<<<<<< HEAD
  version = "4348";
=======
  version = "4350";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "4350";
=======
  version = "4348";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "UltimateDoomBuilder";
    repo = "UltimateDoomBuilder";
    tag = "R${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-6L8dND/QGK4j5rllO7RyErPDb4x04vAbIZC1BYJME9c=";
=======
<<<<<<< HEAD
    hash = "sha256-6L8dND/QGK4j5rllO7RyErPDb4x04vAbIZC1BYJME9c=";
=======
    hash = "sha256-tG2tg0j0J/lnX6CFTX27zuPf2HMCdXOqrhCzcTwznK0=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-tG2tg0j0J/lnX6CFTX27zuPf2HMCdXOqrhCzcTwznK0=";
=======
    hash = "sha256-6L8dND/QGK4j5rllO7RyErPDb4x04vAbIZC1BYJME9c=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    # The build embeds the commit count and short hash, which upstream reads from git
    deepClone = true;
    postFetch = ''
      git -C "$out" rev-list --count HEAD > "$out/COMMIT_COUNT"
      git -C "$out" rev-parse --short=7 HEAD > "$out/COMMIT_HASH"
      rm -rf "$out/.git"
    '';
  };

  nativeBuildInputs = [
    msbuild
    makeWrapper
    copyDesktopItems
    autoPatchelfHook
  ];

  buildInputs = [
    libGL
    libpng
    libx11
    libxfixes
    # for the bundled elfbsp nodebuilder
    llvmPackages.libcxx
    llvmPackages.libunwind
  ];

  postPatch = ''
    # Replace git-based version generation with the values written in postFetch, since .git directory is not available.
    # The build system runs git commands to get commit count and hash, then uses them in version strings.
    # We disable the git Exec commands and set static PropertyGroup values instead.
    for file in Source/Core/BuilderMono.csproj Source/Plugins/BuilderModes/BuilderModesMono.csproj; do
      # Remove git Exec commands (they would fail without .git directory)
      sed -i '/<Exec Command="git/,/<\/Exec>/d' "$file"
      # Replace conditional defaults with static values
      sed -i "s/>0<\/GitCommitCount>/>$(cat COMMIT_COUNT)<\/GitCommitCount>/g" "$file"
      sed -i "s/>0<\/GitCommitHash>/>$(cat COMMIT_HASH)<\/GitCommitHash>/g" "$file"
    done
  '';

  buildPhase = ''
    runHook preBuild

    # Won't compile without windows codepage identifier for UTF-8
    msbuild /nologo /verbosity:minimal -p:Configuration=Release /p:codepage=65001 ./BuilderMono.sln

    cp builder.sh Build/builder
    chmod +x Build/builder

    # Build native library with:
    # - UDB_LINUX=1 for proper mouse input handling
    # - NO_SSE=1 on aarch64 to disable SSE intrinsics
    $CXX -std=c++14 -O2 -shared -o Build/libBuilderNative.so -fPIC \
      -DUDB_LINUX=1 \
      ${lib.optionalString stdenv.hostPlatform.isAarch64 "-DNO_SSE=1"} \
      -I Source/Native \
      Source/Native/*.cpp \
      Source/Native/OpenGL/*.cpp \
      Source/Native/OpenGL/gl_load/*.c \
      -lX11 -lXfixes -ldl

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/{bin,opt,share/icons/hicolor/64x64/apps}

    cp -r Build $out/opt/UltimateDoomBuilder

    substituteInPlace $out/opt/UltimateDoomBuilder/builder --replace-fail mono ${mono}/bin/mono
    substituteInPlace $out/opt/UltimateDoomBuilder/builder --replace-fail Builder.exe $out/opt/UltimateDoomBuilder/Builder.exe

    # OpenGL and other libraries are loaded dynamically by Mono at runtime
    wrapProgram $out/opt/UltimateDoomBuilder/builder \
      --prefix LD_LIBRARY_PATH : "${
        lib.makeLibraryPath [
          libGL
          libpng
          libx11
        ]
      }"

    ln -s $out/opt/UltimateDoomBuilder/builder $out/bin/ultimate-doom-builder

    cp flatpak/icons/64x64/io.github.ultimatedoombuilder.ultimatedoombuilder.png $out/share/icons/hicolor/64x64/apps/ultimate-doom-builder.png

    runHook postInstall
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "ultimate-doom-builder";
      exec = "ultimate-doom-builder";
      icon = "ultimate-doom-builder";
      desktopName = "Ultimate Doom Builder";
      comment = finalAttrs.meta.description;
      categories = [
        "Game"
        "Development"
        "Graphics"
        "3DGraphics"
      ];
    })
  ];

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--version-regex"
      "^R([0-9]+)$"
    ];
  };

  meta = {
    homepage = "https://github.com/UltimateDoomBuilder/UltimateDoomBuilder";
    description = "Advanced Doom map editor based on Doom Builder 2 with Mono support";
    mainProgram = "ultimate-doom-builder";
    longDescription = ''
      Ultimate Doom Builder is a map editor for Doom, Heretic, Hexen, and Strife.
      It is a continuation of Doom Builder 2 with many new features and improvements,
      including cross-platform support via Mono.
    '';
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [ sophronesis ];
  };
})
