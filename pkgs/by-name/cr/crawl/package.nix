{
  lib,
  stdenv,
  buildPackages,
  fetchFromGitHub,
  advancecomp,
  dejavu_fonts,
  freetype,
  libGL,
  libGLU,
  libpng,
  lua5_4,
  ncurses,
  perl,
  pkg-config,
  pngcrush,
  python3,
  SDL2,
  SDL2_image,
  SDL2_mixer,
  sqlite,
  versionCheckHook,
  which,
  writableTmpDirAsHomeHook,
  zlib,
  tileMode ? false,
  enableSound ? tileMode,
}:

let
  binaryName = if tileMode then "crawl-tiles" else "crawl";
in
stdenv.mkDerivation (finalAttrs: {
  pname = binaryName;
  version = "0.35.0";

  src = fetchFromGitHub {
    owner = "crawl";
    repo = "crawl";
    tag = finalAttrs.version;
    hash = "sha256-kk99TplNjeJ6s9E9baA2B3V2nlfJ39ni3GujIZjUTRI=";
  };

  sourceRoot = "${finalAttrs.src.name}/crawl-ref";

  postPatch = ''
    echo "${finalAttrs.version}" > source/util/release_ver
    patchShebangs source/util

    # Use the libraries from nixpkgs
    rm -rf source/contrib
  ''
  + lib.optionalString tileMode ''
    substituteInPlace source/util/find_font \
      --replace-fail '/usr/share/fonts /usr/local/share/fonts /usr/*/lib/X11/fonts' '${dejavu_fonts}/share/fonts'
    substituteInPlace source/windowmanager-sdl.cc \
      --replace-fail '<SDL_image.h>' '<SDL2/SDL_image.h>'
  '';

  strictDeps = true;
  __structuredAttrs = true;

  depsBuildBuild = [ buildPackages.stdenv.cc ];

  nativeBuildInputs = [
    advancecomp
    perl
    pkg-config
    pngcrush
    (python3.withPackages (ps: [ ps.pyyaml ]))
    which
  ];

  # Still unstable with luajit
  buildInputs = [
    lua5_4
    ncurses
    sqlite
    zlib
  ]
  ++ lib.optionals tileMode [
    SDL2
    SDL2_image
    freetype
    libGL
    libGLU
    libpng
  ]
  ++ lib.optionals enableSound [ SDL2_mixer ];

  makeFlags = [
    "--directory=source"
    "prefix=${placeholder "out"}"
    "DATADIR=${placeholder "out"}/share/crawl"
    "SAVEDIR=~/.crawl"
    "GAME=${binaryName}"
    "FORCE_CC=${stdenv.cc.targetPrefix}cc"
    "FORCE_CXX=${stdenv.cc.targetPrefix}c++"
    "HOSTCXX=${buildPackages.stdenv.cc.targetPrefix}c++"
    "FORCE_PKGCONFIG=y"
  ]
  ++ lib.optionals tileMode [ "TILES=y" ]
  ++ lib.optionals enableSound [ "SOUND=y" ];

  enableParallelBuilding = true;

  installTargets = [
    "install"
    "install-xdg-data"
  ];

  postInstall = ''
    substituteInPlace $out/share/applications/*.desktop \
      --replace-fail "Exec=$out/bin/" "Exec="
  '';

  nativeInstallCheckInputs = [
    versionCheckHook
    writableTmpDirAsHomeHook
  ];
  versionCheckProgramArg = "-version";
  versionCheckKeepEnvironment = [ "HOME" ];
  doInstallCheck = true;

  meta = {
    description = "Open-source, single-player, role-playing roguelike game";
    homepage = "https://crawl.develz.org/";
    changelog = "https://github.com/crawl/crawl/blob/${finalAttrs.version}/crawl-ref/docs/changelog.txt";
    longDescription = ''
      Dungeon Crawl: Stone Soup, an open-source, single-player, role-playing
      roguelike game of exploration and treasure-hunting in dungeons filled
      with dangerous and unfriendly monsters in a quest to rescue the
      mystifyingly fabulous Orb of Zot.
    '';
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
    license = with lib.licenses; [
      gpl2Plus
      bsd2
      bsd3
      mit
      lib.licenses.zlib
      cc0
    ];
    maintainers = with lib.maintainers; [ iedame ];
    mainProgram = binaryName;
  };
})
