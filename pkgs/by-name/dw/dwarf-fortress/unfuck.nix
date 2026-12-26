{
  stdenv,
  lib,
  fetchFromGitHub,
  fetchpatch,
  cmake,
  libGL,
  libsm,
  SDL,
  SDL_image,
  SDL_ttf,
  glew,
  openal-soft,
  ncurses,
  gtk3,
  libsndfile,
  zlib,
  dfVersion,
  pkg-config,
}:

let
  inherit (lib)
    getAttr
    hasAttr
    licenses
    maintainers
    platforms
    versionOlder
    ;

  unfuck-releases = {
    "0.44.12" = {
      unfuckRelease = "0.44.12";
      owner = "svenstaro";
      rev = "0.44.12";
      hash = "sha256-f9vDe3Q3Vl2hFLCPSzYtqyv9rLKBKEnARZTu0MKaX88=";
    };
    "0.47.05" = {
      unfuckRelease = "0.47.05-final";
      owner = "cizra";
      rev = "29fddba2ad92039b95d8873b9b05bbded7111fd0";
      hash = "sha256-ogeHYvyaJMhU3yXMAS0XwJ/H/15H9iXNusnmcbfPWOo=";
    };
  };

  release =
    if hasAttr dfVersion unfuck-releases then
      getAttr dfVersion unfuck-releases
    else
      throw "[unfuck] Unknown Dwarf Fortress version: ${dfVersion}";
in

stdenv.mkDerivation {
  pname = "dwarf_fortress_unfuck";
  version = release.unfuckRelease;

  src = fetchFromGitHub {
    repo = "dwarf_fortress_unfuck";
    inherit (release) owner rev hash;
  };

  patches = lib.optionals (versionOlder release.unfuckRelease "0.47.05") [
    (fetchpatch {
      name = "fix-noreturn-returning.patch";
      url = "https://github.com/svenstaro/dwarf_fortress_unfuck/commit/6dcfe5ae869fddd51940c6c37a95f7bc639f4389.patch";
      hash = "sha256-b9eI3iR7dmFqCrktPyn6QJ9U2A/7LvfYRS+vE3BOaqk=";
    })
    (fetchpatch {
      name = "use-the-glew-cmake-target.patch";
      url = "https://github.com/svenstaro/dwarf_fortress_unfuck/commit/abd2961836ace8cf6277ceff997b02704c6edd7a.patch";
      hash = "sha256-2VS/Mvhl6oLoMcH4x3hX9RO0VrHha8hhkdKwN0ZfUTs=";
    })
  ];

  postPatch = ''
    substituteInPlace CMakeLists.txt \
      --replace-fail "cmake_minimum_required(VERSION 2.8)" "cmake_minimum_required(VERSION 3.10)"

    sed -i "1i #include <cstdint>" g_src/files.h
  ''
  # Use GTK 3 like 0.47.05, as upstream did in
  # https://github.com/svenstaro/dwarf_fortress_unfuck/commit/49223b16c752deec3802a1cc6db887dc0f06b408
  + lib.optionalString (versionOlder release.unfuckRelease "0.47.05") ''
    substituteInPlace CMakeLists.txt \
      --replace-fail "find_package(GTK2 REQUIRED gtk)" "find_package(PkgConfig REQUIRED)
    pkg_search_module(GTK REQUIRED gtk+-3.0)" \
      --replace-fail "\''${GTK2_INCLUDE_DIRS}" "\''${GTK_INCLUDE_DIRS}" \
      --replace-fail "\''${GTK2_LIBRARIES}" "\''${GTK_LIBRARIES}"
  '';

  nativeBuildInputs = [
    cmake
    pkg-config
  ];
  buildInputs = [
    libsm
    SDL
    SDL_image
    SDL_ttf
    glew
    openal-soft
    ncurses
    libsndfile
    zlib
    libGL
    gtk3
  ];

  # Don't strip unused symbols; dfhack hooks into some of them.
  dontStrip = true;

  installPhase = ''
    install -D -m755 ../build/libgraphics.so $out/lib/libgraphics.so
  '';

  # Breaks dfhack because of inlining.
  hardeningDisable = [ "fortify" ];

  passthru = { inherit dfVersion; };

  meta = {
    description = "Unfucked multimedia layer for Dwarf Fortress";
    homepage = "https://github.com/svenstaro/dwarf_fortress_unfuck";
    license = licenses.free;
    platforms = platforms.linux;
    maintainers = with maintainers; [
      numinit
      cizra
    ];
  };
}
