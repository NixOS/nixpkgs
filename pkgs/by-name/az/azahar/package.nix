{
  boost192,
  catch2_3,
  cmake,
  cryptopp,
  cpp-jwt,
  doxygen,
  dynarmic,
  enet,
  fetchFromGitHub,
  fmt,
  ffmpeg_7-headless,
  glslang,
  httplib,
  inih,
  lib,
  libGL,
  libunwind,
  libusb1,
  moltenvk,
  nlohmann_json,
  oaknut,
  openal,
  openssl,
  pipewire,
  pkg-config,
  portaudio,
  python3,
  robin-map,
  SDL2,
  soundtouch,
  stdenv,
  versionCheckHook,
  vulkan-headers,
  vulkan-memory-allocator,
  xbyak,
  libxext,
  libx11,
  libxcb,
  enableQtTranslations ? true,
  qt6,
  gtk3,
  gsettings-desktop-schemas,
  enableCubeb ? true,
  cubeb,
  useDiscordRichPresence ? true,
  rapidjson,
  enableSSE42 ? true, # Disable if your hardware doesn't support SSE 4.2 (mainly CPUs before 2011)
  gamemode,
  enableGamemode ? lib.meta.availableOn stdenv.hostPlatform gamemode,
  nix-update-script,
  darwinMinVersionHook,
  fetchpatch,
}:
let
  inherit (lib)
    optionals
    optionalString
    cmakeBool
    getLib
    ;

  # Games crash on darwin without the ICL/libc++ 22 fix.
  # Drop when the default Boost is 1.92+
  # https://github.com/boostorg/icl/pull/54
  boost = boost192;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "azahar";
  version = "2127.1.1";

  src = fetchFromGitHub {
    owner = "azahar-emu";
    repo = "azahar";
    tag = finalAttrs.version;
    postCheckout = ''
      git -C "$out/externals" submodule update --init \
        teakra zstd discord-rpc spirv-headers spirv-tools sirit xxHash \
        faad2/faad2 lodepng/lodepng dds-ktx nihstro microtar "$out/dist/compatibility_list"
      echo "${finalAttrs.version}" > "$out/GIT-TAG"
      git -C "$out" rev-parse HEAD > "$out/GIT-COMMIT"
    '';
    hash = "sha256-2oxicrbaGOvJ7nANP8E0dn36iBvufzPByhxL8yKRgvg=";
  };

  patches = [ ./quartzcore.patch ];

  strictDeps = true;
  nativeBuildInputs = [
    cmake
    doxygen
    python3
    pkg-config
    qt6.wrapQtAppsHook
  ];

  buildInputs = [
    boost
    catch2_3
    cryptopp
    cpp-jwt
    (dynarmic.override { inherit boost; })
    enet
    fmt
    ffmpeg_7-headless
    glslang
    httplib
    inih
    libGL
    libunwind
    libusb1
    nlohmann_json
    openal
    openssl
    portaudio
    robin-map
    qt6.qtbase
    qt6.qtmultimedia
    qt6.qttools
    soundtouch
    SDL2
    vulkan-headers
    vulkan-memory-allocator

    # https://github.com/azahar-emu/azahar/issues/1283
    # spirv-tools
    # spirv-headers

    # Azahar uses zstd_seekable which is not currently packaged in nixpkgs
    # zstd
  ]
  ++ optionals stdenv.hostPlatform.isx86_64 [ xbyak ]
  ++ optionals stdenv.hostPlatform.isAarch64 [ oaknut ]
  ++ optionals enableQtTranslations [ qt6.qttools ]
  ++ optionals enableCubeb [ cubeb ]
  ++ optionals useDiscordRichPresence [ rapidjson ]
  ++ optionals stdenv.hostPlatform.isLinux [
    pipewire
    qt6.qtwayland
    libx11
    libxcb
    libxext
  ]
  ++ optionals stdenv.hostPlatform.isDarwin [
    moltenvk
    (darwinMinVersionHook "13.4")
  ];

  postPatch = ''
    # We already know the submodules are present
    substituteInPlace CMakeLists.txt \
      --replace-fail "check_submodules_present()" ""
  ''
  # Add gamemode
  + optionalString enableGamemode ''
    substituteInPlace externals/gamemode/include/gamemode_client.h \
      --replace-fail "libgamemode.so.0" "${getLib gamemode}/lib/libgamemode.so.0"
  ''
  # With Qt 6.12, include/QtGui/qwindowdefs.h is an unguarded forwarder whose
  # #include_next resolves to itself, so #import skips the real header
  + optionalString stdenv.hostPlatform.isDarwin ''
    substituteInPlace src/citra_qt/util/metal_util.h \
      --replace-fail '#import "qwindowdefs.h"' '#include <qwindowdefs.h>'
    substituteInPlace src/citra_qt/util/metal_util.mm \
      --replace-fail '#import <qwindowdefs.h>' '#include <qwindowdefs.h>'
  '';

  cmakeFlags = [
    (cmakeBool "USE_SYSTEM_LIBS" true)
    (cmakeBool "DISABLE_SYSTEM_LODEPNG" true)
    (cmakeBool "DISABLE_SYSTEM_VMA" true)
    (cmakeBool "DISABLE_SYSTEM_ZSTD" true)
    (cmakeBool "DISABLE_SYSTEM_SPIRV_HEADERS" true)
    (cmakeBool "ENABLE_QT_TRANSLATION" enableQtTranslations)
    (cmakeBool "ENABLE_CUBEB" enableCubeb)
    (cmakeBool "ENABLE_DISCORD_RPC" useDiscordRichPresence)
    (cmakeBool "ENABLE_SSE42" enableSSE42)
  ]
  ++ lib.optional stdenv.hostPlatform.isDarwin (cmakeBool "USE_SYSTEM_MOLTENVK" true);

  installPhase = optionalString stdenv.hostPlatform.isDarwin ''
    runHook preInstall

    mkdir -p $out/Applications $out/bin

    cp ./bin/Release/azahar-room $out/bin
    cp -r ./bin/Release/azahar.app $out/Applications

    # launch through the bundle, the app warns when run directly
    cat << EOF > $out/bin/azahar
    #!${stdenv.shell}
    exec open -na "$out/Applications/azahar.app" --args "\$@"
    EOF
    chmod +x $out/bin/azahar

    runHook postInstall
  '';

  preFixup = ''
    qtWrapperArgs+=(
      --prefix XDG_DATA_DIRS : "${gsettings-desktop-schemas}/share/gsettings-schemas/${gsettings-desktop-schemas.name}"
      --prefix XDG_DATA_DIRS : "${gtk3}/share/gsettings-schemas/${gtk3.name}"
      ${optionalString stdenv.hostPlatform.isDarwin "--prefix DYLD_LIBRARY_PATH : ${
        lib.makeLibraryPath [ moltenvk ]
      }"}
    )
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;
  # bin/azahar goes through `open` on darwin, which prints nothing
  versionCheckProgram = optionalString stdenv.hostPlatform.isDarwin "${placeholder "out"}/Applications/azahar.app/Contents/MacOS/azahar";
  versionCheckProgramArg = "-v";
  preVersionCheck = ''
    export QT_QPA_PLATFORM=offscreen
  '';
  versionCheckKeepEnvironment = [
    "QT_QPA_PLATFORM"
  ]
  # asserts without HOME when the build user isn't in /etc/passwd
  ++ optionals stdenv.hostPlatform.isDarwin [ "HOME" ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Open-source 3DS emulator project based on Citra";
    homepage = "https://github.com/azahar-emu/azahar";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [
      iedame
      marcin-serwin
    ];
    mainProgram = "azahar";
    platforms = with lib.platforms; linux ++ darwin;
  };
})
