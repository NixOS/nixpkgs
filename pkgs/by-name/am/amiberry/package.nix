{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  curl,
  enet,
  flac,
  libGL,
  libmpeg2,
  libmpg123,
  libpcap,
  libpng,
  libserialport,
  nlohmann_json,
  portmidi,
  sdl3,
  sdl3-image,
  zstd,
  # IPF disk images, only free for non-commercial use
  withCapsimage ? false,
  capsimage,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "amiberry";
  version = "8.6.1";

  src = fetchFromGitHub {
    owner = "BlitterStudio";
    repo = "amiberry";
    tag = "v${finalAttrs.version}";
    hash = "sha256-hVxgmmpZnPXqMdx029k8z/cuigvmDBauTeH7rRlMVvw=";
  };

  nativeBuildInputs = [
    cmake
  ];

  buildInputs = [
    curl
    enet
    flac
    libGL
    libmpeg2
    libmpg123
    libpcap
    libpng
    libserialport
    nlohmann_json
    portmidi
    sdl3
    sdl3-image
    zstd
  ];

  enableParallelBuilding = true;

  # the bundled capsimage is only free for non-commercial use
  postInstall = ''
    rm $out/lib/amiberry/libcapsimage.so
  ''
  + lib.optionalString withCapsimage ''
    ln -s ${capsimage}/lib/libcapsimage.so $out/lib/amiberry/
  '';

  meta = {
    homepage = "https://github.com/BlitterStudio/amiberry";
    changelog = "https://github.com/BlitterStudio/amiberry/releases/tag/v${finalAttrs.version}";
    description = "Optimized Amiga emulator for Linux/macOS";
    license = lib.licenses.gpl3;
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [
      samirbgno
      iedame
    ];
    mainProgram = "amiberry";
  };
})
