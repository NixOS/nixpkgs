{
  lib,
  stdenv,
  fetchFromGitHub,

  meson,
  ninja,
  pkg-config,
  makeWrapper,
  wayland-scanner,

  gtk4,
  gtk4-layer-shell,
  libadwaita,
  wayland-protocols,
  ffmpeg,
  libva,
  libdrm,
  pipewire,
  rubberband,
  libgbm,
  libGL,

  wl-clipboard,
  gifski,
  tesseract,

  enableOcr ? true,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "waytator";
  version = "1.8.0";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "faetalize";
    repo = "waytator";
    tag = "v${finalAttrs.version}";
    hash = "sha256-uXvag328FxI7aL04ToDJ6JivF8gEeNCmfK49TPD2Omk=";
  };

  depsBuildBuild = [ pkg-config ];

  nativeBuildInputs = [
    meson
    ninja
    pkg-config
    makeWrapper
    wayland-scanner
  ];

  buildInputs = [
    gtk4
    libadwaita
    gtk4-layer-shell
    wayland-protocols
    ffmpeg
    libva
    libdrm
    pipewire
    rubberband
    libgbm
    libGL
  ];

  postFixup = ''
    wrapProgram $out/bin/waytator \
      --prefix PATH : ${
        lib.makeBinPath (
          [
            wl-clipboard
            gifski
          ]
          # waytator only runs tesseract in English
          ++ lib.optional enableOcr (tesseract.override { enableLanguages = [ "eng" ]; })
        )
      }
  '';

  mesonBuildType = "release";

  meta = {
    homepage = "https://github.com/faetalize/waytator";
    description = "Fast screen capture and editing";
    license = lib.licenses.gpl3Plus;
    mainProgram = "waytator";
    maintainers = with lib.maintainers; [
      _74k1
      reo101
    ];
    platforms = lib.platforms.linux;
  };
})
