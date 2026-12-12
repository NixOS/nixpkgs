{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  gettext,
  ninja,
  pkg-config,
  makeWrapper,
  wayland,
  wayland-protocols,
  wayland-scanner,
  libGL,
  libxkbcommon,
  harfbuzz,
  freetype,
  fontconfig,
  tomlplusplus,
  libwebp,
  libjxl,
  lcms2,
  pcre2,
  zlib,
  sdbus-cpp_2,
  doctest,
  shared-mime-info,
  hicolor-icon-theme,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "nordend";
  version = "0.16.0";

  src = fetchFromGitHub {
    owner = "0rgl";
    repo = "nordend-fm";
    tag = "v${finalAttrs.version}";
    hash = "sha256-EpIfurWydniSxcgSVe05ANB9/WL+BvaEa812eUwIX3E=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    cmake
    gettext
    ninja
    pkg-config
    wayland-scanner
    makeWrapper
  ];

  buildInputs = [
    wayland
    wayland-protocols
    wayland-scanner
    libGL
    libxkbcommon
    harfbuzz
    freetype
    fontconfig
    tomlplusplus
    libwebp
    libjxl
    lcms2
    pcre2
    zlib
    sdbus-cpp_2
  ];

  checkInputs = [
    doctest
    shared-mime-info
  ];

  cmakeFlags = [
    (lib.cmakeBool "NORDEND_WERROR" false)
    (lib.cmakeBool "NORDEND_BUILD_TESTS" true)
  ];

  doCheck = true;

  postFixup = ''
    wrapProgram $out/bin/nordend \
      --suffix XDG_DATA_DIRS : ${shared-mime-info}/share:${hicolor-icon-theme}/share
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Fast, native file manager for Wayland, made for photographers";
    homepage = "https://github.com/0rgl/nordend-fm";
    changelog = "https://github.com/0rgl/nordend-fm/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.mit;
    platforms = [ "x86_64-linux" ];
    mainProgram = "nordend";
    maintainers = [ lib.maintainers._0rgl ];
  };
})
