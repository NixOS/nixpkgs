{
  cmake,
  fetchFromGitHub,
  fetchpatch2,
  fpattern,
  lib,
  SDL2,
  stdenv,
  writeShellScript,
  nix-update-script,
}:

let
  launcher = writeShellScript "fallout-ce" ''
    set -eu
    assetDir="''${XDG_DATA_HOME:-$HOME/.local/share}/fallout-ce"
    [ -d "$assetDir" ] || mkdir -p "$assetDir"
    cd "$assetDir"

    notice=0 fault=0
    requiredFiles=(master.dat critter.dat)
    for f in "''${requiredFiles[@]}"; do
      if [ ! -f "$f" ] && [ ! -f "$(tr '[:lower:]' '[:upper:]' <<< "$f")" ]; then
        echo "Required file $f not found in $PWD"
        notice=1 fault=1
      fi
    done

    if [ ! -d "data/sound/music" ] && [ ! -d "DATA/SOUND/MUSIC" ]; then
      echo "data/sound/music directory not found in $PWD. This may prevent in-game music from functioning."
      notice=1
    fi

    if [ $notice -ne 0 ]; then
      echo "Please reference the installation instructions at https://github.com/alexbatalov/fallout1-ce"
    fi

    if [ $fault -ne 0 ]; then
      exit $fault;
    fi

    exec "@game@" "$@"
  '';
in

stdenv.mkDerivation (finalAttrs: {
  pname = "fallout-ce";
  version = "1.1.0";

  src = fetchFromGitHub {
    owner = "alexbatalov";
    repo = "fallout1-ce";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ZiBoF3SL00sN0QrD3fkWG9SAknumOvzRB1oQJff6ITA=";
  };

  patches = [
    # Fix case-sensitive filesystems issue when save/load games
    (fetchpatch2 {
      url = "https://github.com/alexbatalov/fallout1-ce/commit/fbd25f00e9ccfb5391e394272d536206bb86678b.patch?full_index=1";
      sha256 = "sha256-MylI1DZwaANuScyRJ7fXch3aym8n6BDRhccAXAyvU70=";
    })
  ];

  nativeBuildInputs = [ cmake ];

  buildInputs = [ SDL2 ];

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
  # use SDL2 from nixpkgs, and stay in the launcher's data directory instead of
  # changing to the one containing the .app, which is in the read-only store
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    substituteInPlace CMakeLists.txt \
      --replace-fail 'add_subdirectory("third_party/sdl2")' 'find_package(SDL2 REQUIRED)'
    substituteInPlace src/plib/gnw/winmain.cc \
      --replace-fail "chdir(basePath);" ""
  '';

  installPhase = ''
    runHook preInstall
  ''
  + lib.optionalString stdenv.hostPlatform.isLinux ''
    install -D fallout-ce $out/libexec/fallout-ce
    install -D ${launcher} $out/bin/fallout-ce
    substituteInPlace $out/bin/fallout-ce --subst-var-by game "$out/libexec/fallout-ce"
  ''
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    mkdir -p $out/Applications $out/bin
    cp -r "Fallout Community Edition.app" $out/Applications/

    # the bundle starts the launcher, so that it also works from Finder
    macos="$out/Applications/Fallout Community Edition.app/Contents/MacOS"
    mv "$macos/Fallout Community Edition" "$macos/fallout-ce"
    install ${launcher} "$macos/Fallout Community Edition"
    substituteInPlace "$macos/Fallout Community Edition" --subst-var-by game "$macos/fallout-ce"
    ln -s "$macos/Fallout Community Edition" $out/bin/fallout-ce
  ''
  + ''
    runHook postInstall
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Fallout for modern operating systems";
    longDescription = ''
      Fully working re-implementation of Fallout, with the same original gameplay, engine bugfixes, and some quality of life improvements.
      You must own the game and copy the files to the specified folder to play.
    '';
    homepage = "https://github.com/alexbatalov/fallout1-ce";
    license = lib.licenses.sustainableUse;
    maintainers = with lib.maintainers; [
      hughobrien
      iedame
    ];
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
    mainProgram = "fallout-ce";
  };
})
