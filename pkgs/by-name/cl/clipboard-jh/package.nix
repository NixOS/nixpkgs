{
  lib,
  stdenv,
  gcc15Stdenv,
  fetchFromGitHub,
  cmake,
  libffi,
  pkg-config,
  wayland-protocols,
  wayland-scanner,
  wayland,
  libx11,
  nix-update-script,
  alsa-lib,
  openssl,
}:

let
  # GCC 16 breaks the build; Darwin needs clang for upstream's -fobjc-arc flag.
  stdenv' = if stdenv.hostPlatform.isDarwin then stdenv else gcc15Stdenv;
in
stdenv'.mkDerivation (finalAttrs: {
  pname = "clipboard-jh";
  version = "0.10.0";

  src = fetchFromGitHub {
    owner = "Slackadays";
    repo = "clipboard";
    rev = finalAttrs.version;
    hash = "sha256-3SloqijgbX3XIwdO2VBOd61or7tnByi7w45dCBKTkm8=";
  };

  postPatch = ''
    sed -i "/CMAKE_OSX_ARCHITECTURES/d" CMakeLists.txt
  '';

  nativeBuildInputs = [
    cmake
    pkg-config
    wayland-scanner
  ];

  buildInputs = [
    openssl
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    libffi
    wayland-protocols
    wayland
    libx11
    alsa-lib
  ];

  cmakeBuildType = "MinSizeRel";

  cmakeFlags = [
    "-Wno-dev"
    "-DINSTALL_PREFIX=${placeholder "out"}"
  ];

  postInstall = lib.optionalString stdenv.hostPlatform.isLinux ''
    install -Dm644 ../app.getclipboard.Clipboard.desktop -t $out/share/applications
    install -Dm644 ../app.getclipboard.Clipboard.png -t $out/share/icons/hicolor/512x512/apps
  '';

  postFixup = lib.optionalString stdenv.hostPlatform.isLinux ''
    patchelf $out/bin/cb --add-rpath $out/lib
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Cut, copy, and paste anything, anywhere, all from the terminal";
    homepage = "https://github.com/Slackadays/clipboard";
    license = lib.licenses.gpl3Only;
    maintainers = [ ];
    platforms = lib.platforms.all;
    mainProgram = "cb";
  };
})
