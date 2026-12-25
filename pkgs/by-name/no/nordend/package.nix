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
  doctest,
  shared-mime-info,
  hicolor-icon-theme,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "nordend";
  version = "0.17.1";

  src = fetchFromGitHub {
    owner = "0rgl";
    repo = "nordend";
    tag = "v${finalAttrs.version}";
    hash = "sha256-UFTr7UhHNmWY5WE//wQLUoiLlgFebsBjTHU0ew+AnFo=";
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
    homepage = "https://github.com/0rgl/nordend";
    changelog = "https://github.com/0rgl/nordend/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.mit;
    platforms = [ "x86_64-linux" ];
    mainProgram = "nordend";
    maintainers = [ lib.maintainers._0rgl ];
  };
})
