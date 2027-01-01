{
  lib,
  stdenv,
  fetchFromGitHub,
  alsa-lib,
  bzip2,
  cmake,
  libsndfile,
  libvpx,
  libwebp,
  libx11,
  makeWrapper,
  moltenvk,
  mpg123,
  ninja,
  nix-update-script,
  openal,
  pkg-config,
  python3,
  sdl2-compat,
  vulkan-headers,
  vulkan-loader,
  # Whether to include brightmaps, widescreen graphics and fonts, which are
  # based on copyrighted game content and must not be sold
  enableUnfree ? false,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "uzdoom";
  version = "5.0.5";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "UZDoom";
    repo = "UZDoom";
    tag = finalAttrs.version;
    hash = "sha256-A3aYTeHHzZPVdMWDaR2OtNkJ6PdYtZjkHh/t1ighi5k=";
  };

  outputs = [ "out" ] ++ lib.optionals stdenv.hostPlatform.isLinux [ "doc" ];

  # zipdir.py can't parse upstream's timestamp format
  postPatch = ''
    substituteInPlace cmake/gitinfo.h.in --replace-fail "@Timestamp@" "1980-01-01"
  '';

  nativeBuildInputs = [
    cmake
    ninja
    pkg-config
    python3
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [ makeWrapper ];

  buildInputs = [
    bzip2
    libsndfile
    libvpx
    libwebp
    mpg123
    openal
    sdl2-compat
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    alsa-lib
    libx11
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    moltenvk
    vulkan-headers
    vulkan-loader
  ];

  cmakeFlags = [
    (lib.cmakeBool "BUILD_NONFREE" enableUnfree)
    (lib.cmakeBool "DYN_MPG123" false)
    (lib.cmakeBool "DYN_OPENAL" false)
    (lib.cmakeBool "DYN_SNDFILE" false)
    (lib.cmakeBool "FORCE_INTERNAL_WEBP" false)
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    (lib.cmakeFeature "INSTALL_PK3_PATH" "share/games/uzdoom")
    (lib.cmakeBool "SYSTEMINSTALL" true)
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    (lib.cmakeFeature "OPENAL_INCLUDE_DIR" "${openal}/include/AL")
    (lib.cmakeFeature "OPENAL_LIBRARY" "${openal}/lib/libopenal.dylib")
    (lib.cmakeFeature "Vulkan_INCLUDE_DIR" "${vulkan-headers}/include")
    (lib.cmakeFeature "Vulkan_MoltenVK_INCLUDE_DIR" "${lib.getDev moltenvk}/include")
    (lib.cmakeFeature "Vulkan_MoltenVK_LIBRARY" "${moltenvk}/lib/libMoltenVK.dylib")
  ];

  env.GIT_DESCRIBE = finalAttrs.version;

  installPhase = lib.optionalString stdenv.hostPlatform.isDarwin ''
    runHook preInstall

    mkdir -p "$out"/{Applications,bin}
    mv uzdoom.app "$out/Applications/"
    makeWrapper $out/Applications/uzdoom.app/Contents/MacOS/uzdoom $out/bin/uzdoom \
      --chdir $out/Applications/uzdoom.app/Contents/MacOS/

    runHook postInstall
  '';

  # dlopen'd
  postFixup = lib.optionalString stdenv.hostPlatform.isLinux ''
    patchelf $out/bin/uzdoom --add-rpath ${
      lib.makeLibraryPath [
        libx11
        vulkan-loader
      ]
    }
  '';

  passthru.updateScript = nix-update-script { extraArgs = [ "--version-regex=(^[0-9.]+$)" ]; };

  meta = {
    description = "Modern, feature-rich source port for the classic game DOOM";
    longDescription = ''
      UZDoom is a feature centric port for all Doom engine games, based on
      GZDoom, adding an advanced renderer and powerful scripting capabilities
    '';
    homepage = "https://zdoom.org";
    changelog = "https://github.com/UZDoom/UZDoom/releases/tag/${finalAttrs.version}";
    license = [
      lib.licenses.gpl3Plus
    ]
    ++ lib.optional enableUnfree lib.licenses.unfreeRedistributable;
    maintainers = with lib.maintainers; [
      Gliczy
      keenanweaver
      r4v3n6101
    ];
    platforms = with lib.platforms; linux ++ darwin;
    mainProgram = "uzdoom";
    mainDarwinApp = "uzdoom.app";
  };
})
