{
  cmake,
  fetchFromGitHub,
  fetchpatch2,
  fpattern,
  lib,
  SDL2,
  stdenv,
  writeShellScript,
  zlib,
  nix-update-script,
}:

let
  launcher = writeShellScript "fallout2-ce" ''
    set -eu
    assetDir="''${XDG_DATA_HOME:-$HOME/.local/share}/fallout2-ce"
    [ -d "$assetDir" ] || mkdir -p "$assetDir"
    cd "$assetDir"

    notice=0 fault=0
    requiredFiles=(master.dat critter.dat)
    for f in "''${requiredFiles[@]}"; do
      if [ ! -f "$f" ]; then
        echo "Required file $f not found in $PWD, note the files are case-sensitive"
        notice=1 fault=1
      fi
    done

    if [ ! -d "data/sound/music" ] && [ ! -d "sound/music" ]; then
      echo "data/sound/music directory not found in $PWD. This may prevent in-game music from functioning."
      notice=1
    fi

    if [ $notice -ne 0 ]; then
      echo "Please reference the installation instructions at https://github.com/alexbatalov/fallout2-ce"
    fi

    if [ $fault -ne 0 ]; then
      exit $fault;
    fi

    exec "@game@" "$@"
  '';
in

stdenv.mkDerivation (finalAttrs: {
  pname = "fallout2-ce";
  version = "1.3.0";

  src = fetchFromGitHub {
    owner = "alexbatalov";
    repo = "fallout2-ce";
    tag = "v${finalAttrs.version}";
    hash = "sha256-r1pnmyuo3uw2R0x9vGScSHIVNA6t+txxABzgHkUEY5U=";
  };

  patches = [
    # Fix case-sensitive filesystems issue when save/load games
    (fetchpatch2 {
      url = "https://github.com/alexbatalov/fallout2-ce/commit/e770e64a48cd4d0a58a07f8db72839e4747e4c1e.patch?full_index=1";
      sha256 = "sha256-49N6uXwOBL/sE+f+W4nX6Gpwwpmbgvy38B1NjECiia0=";
    })
  ];

  nativeBuildInputs = [ cmake ];

  buildInputs = [
    SDL2
    zlib
  ];

  cmakeFlags = lib.optionals stdenv.hostPlatform.isDarwin [
    # upstream defaults to a universal binary for macOS 10.11
    (lib.cmakeFeature "CMAKE_OSX_ARCHITECTURES" stdenv.hostPlatform.darwinArch)
    (lib.cmakeFeature "CMAKE_OSX_DEPLOYMENT_TARGET" stdenv.hostPlatform.darwinMinVersion)
  ];

  hardeningDisable = [ "format" ];

  postPatch = ''
    substituteInPlace third_party/fpattern/CMakeLists.txt \
      --replace-fail "FetchContent_Populate" "#FetchContent_Populate" \
      --replace-fail "\''${fpattern_SOURCE_DIR}" "${fpattern}/include"
  ''
  # use SDL2 and zlib from nixpkgs, and stay in the launcher's data directory instead
  # of changing to the one containing the .app, which is in the read-only store
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    substituteInPlace CMakeLists.txt \
      --replace-fail 'add_subdirectory("third_party/zlib")' 'find_package(ZLIB REQUIRED)' \
      --replace-fail 'add_subdirectory("third_party/sdl2")' 'find_package(SDL2 REQUIRED)'
    substituteInPlace src/win32.cc \
      --replace-fail "chdir(basePath);" ""
  '';

  installPhase = ''
    runHook preInstall
  ''
  + lib.optionalString stdenv.hostPlatform.isLinux ''
    install -D fallout2-ce $out/libexec/fallout2-ce
    install -D ${launcher} $out/bin/fallout2-ce
    substituteInPlace $out/bin/fallout2-ce --subst-var-by game "$out/libexec/fallout2-ce"
  ''
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    mkdir -p $out/Applications $out/bin
    cp -r "Fallout II Community Edition.app" $out/Applications/

    # the bundle starts the launcher, so that it also works from Finder
    macos="$out/Applications/Fallout II Community Edition.app/Contents/MacOS"
    mv "$macos/Fallout II Community Edition" "$macos/fallout2-ce"
    install ${launcher} "$macos/Fallout II Community Edition"
    substituteInPlace "$macos/Fallout II Community Edition" --subst-var-by game "$macos/fallout2-ce"
    ln -s "$macos/Fallout II Community Edition" $out/bin/fallout2-ce
  ''
  + ''
    runHook postInstall
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Fallout 2 for modern operating systems";
    longDescription = ''
      Fully working re-implementation of Fallout 2, with the same original gameplay, engine bugfixes, and some quality of life improvements.
      You must own the game and copy the files to the specified folder to play.
    '';
    homepage = "https://github.com/alexbatalov/fallout2-ce";
    license = lib.licenses.sustainableUse;
    maintainers = with lib.maintainers; [
      hughobrien
      iedame
    ];
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
    mainProgram = "fallout2-ce";
  };
})
