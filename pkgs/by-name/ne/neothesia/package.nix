{
  rustPlatform,
  fetchFromGitHub,
  lib,
  stdenv,
  ffmpeg_8,
  pkg-config,
  alsa-lib,
  wayland,
  makeWrapper,
  libxkbcommon,
  vulkan-loader,
  libxrender,
  libxi,
  libxcursor,
  libx11,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "neothesia";
  version = "0.5.1";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "PolyMeilex";
    repo = "Neothesia";
    tag = "v${finalAttrs.version}";
    hash = "sha256-h4znhxq4ctA13qiRUL2CTOL++9f826FDycpQTbvZHzs=";
  };

  buildInputs = [
    ffmpeg_8 # ffmpeg-sys-next 9.0.0 does not support ffmpeg 9.1
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    alsa-lib
  ];

  nativeBuildInputs = [
    pkg-config
    makeWrapper
    rustPlatform.bindgenHook
  ];

  cargoHash = "sha256-q539KLDem5Ksv5Zo+l6dLYkkQ84EK6W2OmllZxU5f+s=";

  cargoBuildFlags = [
    "--package=neothesia"
    "--package=neothesia-cli"
  ];

  postInstall =
    lib.optionalString stdenv.hostPlatform.isLinux ''
      wrapProgram $out/bin/neothesia --prefix LD_LIBRARY_PATH : "${
        lib.makeLibraryPath [
          wayland
          libxkbcommon
          vulkan-loader
          libx11
          libxcursor
          libxi
          libxrender
        ]
      }"

      install -Dm 644 flatpak/com.github.polymeilex.neothesia.desktop $out/share/applications/com.github.polymeilex.neothesia.desktop
      install -Dm 644 flatpak/com.github.polymeilex.neothesia.png $out/share/icons/hicolor/256x256/apps/com.github.polymeilex.neothesia.png
      install -Dm 644 default.sf2 $out/share/neothesia/default.sf2
      install -Dm 644 flatpak/com.github.polymeilex.neothesia.metainfo.xml -t $out/share/metainfo
    ''
    + lib.optionalString stdenv.hostPlatform.isDarwin ''
      # Upstream's app bundle, with default.sf2 and settings.ron in Resources
      app=$out/Applications/Neothesia.app
      mkdir -p $app/Contents/MacOS
      cp -r .github/app/Neothesia.app/Contents/{Info.plist,Resources} $app/Contents
      mv $out/bin/neothesia $app/Contents/MacOS
      makeWrapper $app/Contents/MacOS/neothesia $out/bin/neothesia
    '';

  meta = {
    description = "Flashy Synthesia Like Software For Linux, Windows and macOS";
    homepage = "https://github.com/PolyMeilex/Neothesia";
    license = lib.licenses.gpl3;
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
    mainProgram = "neothesia";
    maintainers = [
      lib.maintainers.iedame
      lib.maintainers.naxdy
    ];
  };
})
