{
  # core functions
  lib,
  stdenv,
  fetchFromGitHub,
  makeDesktopItem,

  # buildInputs
  alsa-lib,
  libGL,
  libjack2,
  libx11,
  libxcursor,
  libxext,
  libxrandr,

  # nativeBuildInputs
  cmake,
  copyDesktopItems,
  imagemagick,
  pkg-config,
  python3,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "aida-x";
  version = "1.1.1";

  src = fetchFromGitHub {
    owner = "AidaDSP";
    repo = "aida-x";
    tag = finalAttrs.version;
    fetchSubmodules = true;
    hash = "sha256-enMxNO6fxnevksXhQxJxNUjRH7KPDQJ2ls10a86IORg=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    cmake
    copyDesktopItems
    imagemagick
    pkg-config
    python3
  ];

  buildInputs = [
    alsa-lib
    libGL
    libx11
    libxcursor
    libxext
    libxrandr
  ];

  postPatch = ''
    patchShebangs modules/dpf/utils
  '';

  # The vendored RTNeural requires a CMake older than what CMake 4 accepts.
  cmakeFlags = [ (lib.cmakeFeature "CMAKE_POLICY_VERSION_MINIMUM" "3.5") ];

  desktopItems = [
    (makeDesktopItem {
      name = "aida-x";
      desktopName = "AIDA-X";
      genericName = "Amp Model Player";
      comment = finalAttrs.meta.description;
      exec = "AIDA-X";
      icon = "aida-x";
      categories = [
        "AudioVideo"
        "Audio"
        "Music"
      ];
    })
  ];

  # Upstream defines no install target.
  installPhase = ''
    runHook preInstall

    mkdir -p $out/lib/{lv2,vst3,clap,vst}
    cp -r bin/AIDA-X.lv2 $out/lib/lv2/
    cp -r bin/AIDA-X.vst3 $out/lib/vst3/
    cp bin/AIDA-X.clap $out/lib/clap/
    cp bin/AIDA-X-vst2.so $out/lib/vst/
    install -Dm755 bin/AIDA-X $out/bin/AIDA-X

    mkdir -p $out/share/icons/hicolor/256x256/apps
    magick ../utils/ax.ico $out/share/icons/hicolor/256x256/apps/aida-x.png

    runHook postInstall
  '';

  # The standalone app dlopens libjack.so.0.
  postFixup = ''
    patchelf --add-rpath ${lib.getLib libjack2}/lib $out/bin/AIDA-X
  '';

  meta = {
    description = "Amp model player for AI-trained neural captures of guitar gear";
    homepage = "https://github.com/AidaDSP/aida-x";
    changelog = "https://github.com/AidaDSP/aida-x/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ danielsrojo ];
    mainProgram = "AIDA-X";
    platforms = lib.platforms.linux;
  };
})
