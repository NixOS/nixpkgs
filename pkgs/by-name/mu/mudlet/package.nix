{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchpatch,
  cmake,
  git,
  pkg-config,
  which,
  assimp,
  boost,
  discord-rpc,
  hunspell,
  libGLU,
  libsecret,
  libzip,
  lua5_1,
  pugixml,
  qt6Packages,
  yajl,
  withDiscordRpc ? false,
}:

let
  luaEnv = lua5_1.withPackages (
    ps: with ps; [
      lpeg
      lrexlib-pcre2
      lua-yajl
      luafilesystem
      luasql-sqlite3
      luautf8
      luazip
    ]
  );
  libPathVar = if stdenv.hostPlatform.isDarwin then "DYLD_LIBRARY_PATH" else "LD_LIBRARY_PATH";
in
stdenv.mkDerivation (finalAttrs: {
  pname = "mudlet";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "5.1.0";
=======
<<<<<<< HEAD
  version = "5.1.0";
=======
  version = "5.1.2";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "5.1.2";
=======
  version = "5.1.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "Mudlet";
    repo = "Mudlet";
    rev = "Mudlet-${finalAttrs.version}";
    fetchSubmodules = true;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-SPk4uxBZiZgufU0+OHHgQoGTdcT4SPeyEyJ6142kAVs=";
=======
<<<<<<< HEAD
    hash = "sha256-SPk4uxBZiZgufU0+OHHgQoGTdcT4SPeyEyJ6142kAVs=";
=======
    hash = "sha256-UaxG2pJVYPSilIphandpcZcJUq/enbVVUPvYgZz2nm4=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-UaxG2pJVYPSilIphandpcZcJUq/enbVVUPvYgZz2nm4=";
=======
    hash = "sha256-SPk4uxBZiZgufU0+OHHgQoGTdcT4SPeyEyJ6142kAVs=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  nativeBuildInputs = [
    cmake
    git
    luaEnv
    pkg-config
    qt6Packages.qttools
    qt6Packages.wrapQtAppsHook
    which
  ];

  buildInputs = [
    assimp
    boost
    hunspell
    libGLU
    libsecret
    libzip
    luaEnv
    pugixml
    qt6Packages.qtbase
    qt6Packages.qt5compat
    qt6Packages.qtkeychain
    qt6Packages.qtmultimedia
    yajl
  ]
  ++ lib.optional withDiscordRpc discord-rpc;

  cmakeFlags = [
    # RPATH of binary /nix/store/.../bin/... contains a forbidden reference to /build/
    (lib.cmakeBool "CMAKE_SKIP_BUILD_RPATH" true)
    (lib.cmakeBool "USE_FONTS" false)
    (lib.cmakeBool "USE_OWN_QTKEYCHAIN" false)
    (lib.cmakeBool "USE_UPDATER" false)
  ];

  installPhase = lib.optionalString stdenv.hostPlatform.isDarwin ''
    mkdir -p $out/Applications
    cp -r src/mudlet.app/ $out/Applications/mudlet.app
  '';

  preFixup = ''
    qtWrapperArgs+=(--set LUA_CPATH "${luaEnv}/lib/lua/${lua5_1.luaversion}/?.so")
    ${lib.optionalString withDiscordRpc ''
      qtWrapperArgs+=(--prefix ${libPathVar} : "${lib.makeLibraryPath [ discord-rpc ]}")
    ''}
    qtWrapperArgs+=(--chdir "$out")
  '';

  meta = {
    description = "Crossplatform mud client";
    homepage = "https://www.mudlet.org/";
    maintainers = with lib.maintainers; [
      wyvie
      pstn
      felixalbrigtsen
    ];
    platforms = with lib.platforms; linux ++ darwin;
    license = lib.licenses.gpl2Plus;
    mainProgram = "mudlet";
  };
})
