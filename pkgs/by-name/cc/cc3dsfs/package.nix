{
  stdenv,
  lib,
  fetchFromGitHub,
  makeDesktopItem,
  copyDesktopItems,
  makeWrapper,
  libpulseaudio,
  cmake,
  libgcc,
  git,
  libxrandr,
  libxcursor,
  libgudev,
  flac,
  libvorbis,
  mesa-gl-headers,
  libdrm,
  libgbm,
  libxft,
  harfbuzz,
  xorg-server,
  libxi,
  writeScript,
  udevCheckHook,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "cc3dsfs";
  version = "1.3.0.1";
  sfmlVersion = "3.1.0";
  libusb-cmakeVersion = "v1.0.30-0";
  sheenbidiVersion = "v3.1.0";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "Lorenzooone";
    repo = "cc3dsfs";
    tag = finalAttrs.version;
    hash = "sha256-9oSliq5QORrFR+OC082yAUOHUadUZIwDqHMGygaHQKQ=";
  };

  # The following three sources can't be added from Nixpkgs, because they're used during the build process
  # If someone wants to patch CMakeLists.txt, feel free
  sfml-src = fetchFromGitHub {
    owner = "SFML";
    repo = "SFML";
    tag = finalAttrs.sfmlVersion;
    sha256 = "sha256-DNtOFeabU3yY1AoNS2kKZZAKdYNgPNkqG32PhY6YBDY=";
  };

  libusb-cmake-src = fetchFromGitHub {
    owner = "libusb";
    repo = "libusb-cmake";
    tag = finalAttrs.libusb-cmakeVersion;
    sha256 = "sha256-okywuaQGmVbMu1u/9fwX1UrhiT/6maPYOB/1HypjimY=";
  };

  sheenbidi-src = fetchFromGitHub {
    # Required for SFML
    owner = "Tehreer";
    repo = "SheenBidi";
    tag = finalAttrs.sheenbidiVersion;
    sha256 = "sha256-5f4T7e37TJkedm5+y3xPHAymbVXcEsWa7Me34AE1o7E=";
  };

  nativeBuildInputs = [
    makeWrapper
    cmake
    libgcc
    git
    copyDesktopItems
  ];

  buildInputs = [
    libxrandr.dev
    libxcursor.dev
    libgudev.dev
    flac.dev
    libvorbis.dev
    mesa-gl-headers
    libdrm.dev
    libgbm
    libxft.dev
    harfbuzz.dev
    xorg-server.dev
    libxi.dev
  ];

  cmakeFlags = [
    "-DCMAKE_BUILD_TYPE=Release"
    "-DFETCHCONTENT_SOURCE_DIR_SFML=${finalAttrs.sfml-src}"
    "-DFETCHCONTENT_SOURCE_DIR_LIBUSB=${finalAttrs.libusb-cmake-src}"
    "-DFETCHCONTENT_SOURCE_DIR_SHEENBIDI=${finalAttrs.sheenbidi-src}"
  ];

  passthru.updateScript = writeScript "update-${finalAttrs.pname}" ''
    #!/usr/bin/env nix-shell
    #!nix-shell -i bash -p common-updater-scripts curl jq
    version="$(curl -fsSL 'https://api.github.com/repos/Lorenzooone/cc3dsfs/releases/latest' | jq -r '.tag_name')"
    sfmlversion="$(curl -fsSL 'https://api.github.com/repos/SFML/SFML/releases/latest' | jq -r '.tag_name')"
    libusbversion="$(curl -fsSL 'https://api.github.com/repos/libusb/libusb-cmake/tags' | jq -r '.[0].name')"
    sheenbidiversion="$(curl -fsSL 'https://api.github.com/repos/Tehreer/SheenBidi/releases/latest' | jq -r '.tag_name')"

    update-source-version ${finalAttrs.pname} "$version"
    update-source-version ${finalAttrs.pname} "$sfmlversion" --version-key=sfmlVersion --source-key=sfml-src
    update-source-version ${finalAttrs.pname} "$libusbversion" --version-key=libusb-cmakeVersion --source-key=libusb-cmake-src
    update-source-version ${finalAttrs.pname} "$sheenbidiversion" --version-key=sheenbidiVersion --source-key=sheenbidi-src
  '';

  configPhase = ''
    cmake -B build
  '';

  buildPhase = ''
    cmake --build . --config Release
  '';

  # Package with libpulseaudio, because SFML uses miniaudio (https://www.sfml-dev.org/license/#external-libraries-used-by-sfml),
  # which has no PipeWire backend (https://miniaud.io/docs/manual/index.html#Backends), and so PipeWire environments will encounter
  # a null audio error "Using NULL audio playback device, even though it wasn't requested"
  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin
    ls
    cp bin/cc3dsfs $out/bin/cc3dsfs-unwrapped
    makeWrapper $out/bin/cc3dsfs-unwrapped $out/bin/${finalAttrs.pname} \
      --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath [ libpulseaudio ]}

    mkdir -p $out/lib/udev/rules.d
    cp ../usb_rules/*.rules $out/lib/udev/rules.d/

    runHook postInstall
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ udevCheckHook ];

  desktopItems = [
    (makeDesktopItem {
      name = "cc3dsfs";
      exec = "cc3dsfs";
      desktopName = "cc3dsfs";
      comment = "Video capture software for (3)DS(i) capture cards";
      categories = [ "Utility" ];
    })
  ];

  meta = {
    description = "Video capture software for (3)DS(i) capture cards";
    homepage = "https://github.com/Lorenzooone/cc3dsfs/";
    changelog = "https://github.com/Lorenzooone/cc3dsfs/releases/tag/${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ hypnoticocelot ];
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
    mainProgram = finalAttrs.pname;
  };
})
