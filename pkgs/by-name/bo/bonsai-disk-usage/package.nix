{
  stdenv,
  lib,
  cmake,
  fetchFromGitHub,
  ftxui,
  xxd,
}:
stdenv.mkDerivation {
  pname = "bonsai-disk-usage";
  version = "2.3.1";

  src = fetchFromGitHub {
    owner = "orrnithogalum";
    repo = "bonsai";
    rev = "b0fa690523c788e06a1c6a5c573e54afd071a92e";
    hash = "sha256-JUOgmOsSnh2l6CdgByh3d+c5kQ1PxsVVb92X2VCzqFM=";
  };

  nativeBuildInputs = [
    cmake
    xxd
  ];

  buildInputs = [
    ftxui
  ];

  patches = [
    # Remove FetchContent from CMake
    ./no-fetchcontent.patch
    # Add install phase to CMake
    ./add-install-phase.patch
  ];

  strictDeps = true;
  __structuredAttrs = true;

  meta = {
    description = "Terminal user interface (TUI) remake of the GNOME Baobab disk usage analyzer";
    homepage = "https://github.com/orrnithogalum/bonsai";
    license = lib.licenses.agpl3Plus;
    maintainers = with lib.maintainers; [
      dawoox
    ];
    mainProgram = "bonsai";
    platforms = lib.platforms.linux;
  };
}
