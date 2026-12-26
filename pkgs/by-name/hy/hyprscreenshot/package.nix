{
  lib,
  gcc16Stdenv,
  fetchFromGitHub,
  cmake,
  pkg-config,
  cairo,
  hyprtoolkit,
  hyprutils,
  libdrm,
  libpng,
  libxkbcommon,
  pixman,
  makeBinaryWrapper,
  wl-clipboard,
  libnotify,
  tesseract5,
  gtest,
  ocrLanguages ? [ ],
}:

let
  tesseract = tesseract5.override {
    enableLanguages = lib.unique ([ "eng" ] ++ ocrLanguages);
  };
in

gcc16Stdenv.mkDerivation (finalAttrs: {
  pname = "hyprscreenshot";
  version = "0.1.1";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "hyprwm";
    repo = "hyprscreenshot";
    tag = "v${finalAttrs.version}";
    hash = "sha256-tBQCaDBSXYaR/yCD2dV+55LHEvevulH0VcyAKAs5BOU=";
  };

  # Allow running tests in Release builds.
  postPatch = ''
    substituteInPlace CMakeLists.txt \
      --replace-fail "set(BUILD_TESTING OFF)" ""
    substituteInPlace tests/i18n/Engine.cpp \
      --replace-fail '"de_DE", "C", ""' '"C", ""'
  '';

  nativeBuildInputs = [
    cmake
    pkg-config
    makeBinaryWrapper
  ];

  buildInputs = [
    cairo
    hyprtoolkit
    hyprutils
    libdrm
    libpng
    libxkbcommon
    pixman
  ];

  checkInputs = [
    gtest
  ];

  nativeCheckInputs = [
    tesseract
  ];

  doCheck = true;

  preCheck = ''
    export LD_LIBRARY_PATH="${lib.makeLibraryPath [ tesseract ]}:$LD_LIBRARY_PATH"
  '';

  cmakeFlags = [
    (lib.cmakeBool "BUILD_TESTING" finalAttrs.doCheck)
  ];

  strictDeps = true;

  postFixup = ''
    wrapProgram $out/bin/hyprscreenshot \
      --prefix PATH : ${
        lib.makeBinPath [
          wl-clipboard
          libnotify
          tesseract
        ]
      }
    # Tesseract is loaded dynamically at runtime.
    patchelf --add-rpath ${lib.makeLibraryPath [ tesseract ]} $out/bin/.hyprscreenshot-wrapped
  '';

  meta = {
    description = "Screenshot utility for Wayland";
    homepage = "https://github.com/hyprwm/hyprscreenshot";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ r1w1s1 ];
    teams = [ lib.teams.hyprland ];
    mainProgram = "hyprscreenshot";
    platforms = lib.platforms.linux;
  };
})
