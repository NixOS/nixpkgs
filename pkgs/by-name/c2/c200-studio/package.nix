{
  lib,
  fetchFromGitHub,
  rustPlatform,
  makeWrapper,
  wayland,
  libxkbcommon,
  libglvnd,
  linuxHeaders,
  libc,
  libclang,
}:

let
  libraryPath = lib.makeLibraryPath [
    wayland
    libxkbcommon
    libglvnd
  ];
in
rustPlatform.buildRustPackage {
  pname = "c200-studio";
  version = "0.2.0-unstable-2026-10-16";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "FilipeJrd";
    repo = "c200-studio";
    rev = "85f16b314457bf8c3425809394b8b0b34424f498";
    hash = "sha256-cRRleX55OD1ls3ZWYS2MaUaaY3IyeOLDGfLZ+KSOF6I=";
  };

  cargoLock.lockFile = ./Cargo.lock;

  nativeBuildInputs = [ makeWrapper ];

  env = {
    C_INCLUDE_PATH = lib.makeIncludePath [
      linuxHeaders
      libc.dev
    ];
    LIBCLANG_PATH = "${libclang.lib}/lib";
    LD_LIBRARY_PATH = libraryPath;
  };

  postInstall = ''
    install -Dm644 $src/assets/io.github.c200studio.C200Studio.desktop -t $out/share/applications
    install -Dm644 $src/assets/c200-studio.svg -t $out/share/icons/hicolor/scalable/apps
    install -Dm644 $src/assets/c200-studio.png -t $out/share/icons/hicolor/256x256/apps
  '';

  postFixup = ''
    wrapProgram $out/bin/c200-studio --prefix LD_LIBRARY_PATH : ${libraryPath}
  '';

  meta = {
    description = "Independent Linux app for the Anker PowerConf C200 with live preview and camera controls";
    homepage = "https://github.com/FilipeJrd/c200-studio";
    license = lib.licenses.mit;
    mainProgram = "c200-studio";
    maintainers = with lib.maintainers; [ cbley ];
    platforms = lib.platforms.linux;
  };
}
